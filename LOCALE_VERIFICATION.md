# Locale Verification Guide

## Overview
This guide helps verify that translations are working correctly for:
1. **ManageIQ Core** (Ruby backend translations)
2. **UI-Classic** (JavaScript frontend translations)
3. **Sample Locale Plugin** (Plugin-specific translations)

---

## 1. Verify ManageIQ Core Ruby Translations

### Check locale directory structure:
```bash
ls -la /Users/joerafaniello/Code/manageiq/locale/en/
# Should contain: manageiq.po and manageiq.mo files
```

### Test in Rails console:
```ruby
# Start Rails console
bundle exec rails c

# Verify FastGettext is configured
FastGettext.default_text_domain
# => "manageiq"

# Check available locales
FastGettext.available_locales
# => ["en", ...other locales...]

# Test a core translation
_("Dashboard")
# => "Dashboard" (or translated text if locale is changed)

# Check domain paths
Vmdb::Gettext::Domains.po_paths.to_a
# Should include: "/Users/joerafaniello/Code/manageiq/locale"

# Verify plugin domain is registered
Vmdb::Gettext::Domains.plugin_domains
# Should include: {"sample_locale_plugin" => {...}}
```

---

## 2. Verify UI-Classic JavaScript Translations

### Check ui-classic locale files:
```bash
# If ui-classic is a separate repo/engine
ls -la /path/to/manageiq-ui-classic/app/javascript/locale/
# Should contain: en.json, index.js, etc.
```

### Test in browser console:
```javascript
// Open ManageIQ in browser, open DevTools console

// Check if locale data is loaded
window.locales
// Should contain translation data

// Test a translation (if using jed or similar)
// Example: window.locales.en.translate("Dashboard")
```

---

## 3. Verify Plugin Translations

### A. Check Plugin Locale Files

```bash
cd /Users/joerafaniello/Code/manageiq-sample_locale_plugin

# Check Ruby PO files
ls -la locale/en/
# Should contain: sample_locale_plugin.po

# Check JavaScript JSON files (matches ui-classic structure)
ls -la app/javascript/oldjs/locale/
# Should contain: en.json, index.js
```

### B. Verify Plugin Registration

```ruby
# In Rails console
bundle exec rails c

# Check if plugin is registered
Vmdb::PluginLocaleRegistry.registered?('sample_locale_plugin')
# => true

# Check plugin locale path
Vmdb::PluginLocaleRegistry.locale_path_for('sample_locale_plugin')
# => "/Users/joerafaniello/Code/manageiq-sample_locale_plugin/locale"

# Check plugin JS locale path
Vmdb::PluginLocaleRegistry.js_locale_path_for('sample_locale_plugin')
# => "/Users/joerafaniello/Code/manageiq-sample_locale_plugin/app/javascript/oldjs/locale"

# Verify plugin domain in FastGettext chain
Vmdb::Gettext::Domains.plugin_domains['sample_locale_plugin']
# => {:domain=>"manageiq_sample_locale_plugin", :path=>"/path/to/plugin/locale"}
```

### C. Test Plugin Translations via API

```bash
# Start Rails server
bundle exec rails s

# Test the plugin controller endpoint
curl http://localhost:3000/sample_locale | jq
# Expected output:
# {
#   "welcome": "Welcome to the Sample Locale Plugin",
#   "description": "This plugin demonstrates separate translation management",
#   "items": "You have 5 items"
# }

# Test with count parameter
curl http://localhost:3000/sample_locale?count=1 | jq
# Expected: "You have 1 item" (singular)

# Test about endpoint
curl http://localhost:3000/sample_locale/about | jq
# Expected:
# {
#   "plugin_name": "Sample Locale Plugin",
#   "version": "0.1.0",
#   "purpose": "Demonstrates plugin-specific translation management"
# }
```

### D. Test JavaScript Translations

```javascript
// In browser console after loading ManageIQ with plugin

// Check if plugin locales are loaded
window.pluginLocales
// Should contain: { sample_locale_plugin: { en: {...} } }

// Access plugin translations
window.pluginLocales['sample_locale_plugin']['en']
// Should show the translation data from en.json
```

---

## 4. Automated Test Suite

Create this test file to verify plugin translations:

**File: `spec/controllers/sample_locale_controller_spec.rb`**

```ruby
require 'rails_helper'

RSpec.describe SampleLocaleController, :type => :controller do
  describe "GET #index" do
    it "returns translated welcome message" do
      get :index
      json = JSON.parse(response.body)

      expect(json['welcome']).to eq("Welcome to the Sample Locale Plugin")
      expect(json['description']).to eq("This plugin demonstrates separate translation management")
    end

    it "handles pluralization correctly" do
      get :index, :params => { :count => 1 }
      json = JSON.parse(response.body)
      expect(json['items']).to eq("You have 1 item")

      get :index, :params => { :count => 5 }
      json = JSON.parse(response.body)
      expect(json['items']).to eq("You have 5 items")
    end
  end

  describe "GET #about" do
    it "returns translated plugin information" do
      get :about
      json = JSON.parse(response.body)

      expect(json['plugin_name']).to eq("Sample Locale Plugin")
      expect(json['purpose']).to eq("Demonstrates plugin-specific translation management")
      expect(json['version']).to eq(ManageIQ::SampleLocalePlugin::VERSION)
    end
  end
end
```

Run the test:
```bash
cd /Users/joerafaniello/Code/manageiq-sample_locale_plugin
bundle exec rspec spec/controllers/sample_locale_controller_spec.rb
```

---

## 5. Verify Translation Workflow

### Extract strings from plugin:
```bash
bundle exec rake app:sample_locale_plugin:locale:extract
# Should update: locale/sample_locale_plugin.pot
# Should update: locale/en/sample_locale_plugin.po
```

### Convert PO to JSON:
```bash
bundle exec rake app:sample_locale_plugin:locale:po_to_json
# Should generate: app/javascript/oldjs/locale/en.json
# Should generate: app/javascript/oldjs/locale/index.js
```

### Verify generated files:
```bash
# Check PO file contains your strings
grep "Welcome to the Sample Locale Plugin" locale/en/sample_locale_plugin.po

# Check JSON file contains translations
cat app/javascript/oldjs/locale/en.json | jq '.locale_data.messages'
```

---

## 6. Debug Translation Issues

### Enable FastGettext debug mode:
```ruby
# In Rails console
FastGettext.logger = Logger.new(STDOUT)
FastGettext.logger.level = Logger::DEBUG

# Now test translations - you'll see debug output
_("Welcome to the Sample Locale Plugin")
```

### Check translation lookup chain:
```ruby
# See which domains are being searched
Vmdb::Gettext::Domains.domains.map(&:name)
# => ["manageiq", "manageiq_sample_locale_plugin"]

# Test if string exists in plugin domain
FastGettext.translation_repositories["manageiq_sample_locale_plugin"]["Welcome to the Sample Locale Plugin"]
```

### Common issues:
1. **Translation not found**: Run `rake locale:extract` and `rake locale:po_to_json`
2. **Wrong locale**: Check `FastGettext.locale` and `I18n.locale`
3. **Plugin not registered**: Verify engine initialization and `Vmdb::PluginLocaleRegistry.register` call
4. **PO file not compiled**: Run `msgfmt` to create .mo files or ensure :po type is used

---

## Summary Checklist

- [ ] ManageIQ core locale directory exists: `/Users/joerafaniello/Code/manageiq/locale/en/`
- [ ] Core translations work in Rails console: `_("Dashboard")`
- [ ] Plugin locale directory exists: `/Users/joerafaniello/Code/manageiq-sample_locale_plugin/locale/en/`
- [ ] Plugin JS locale directory exists: `/Users/joerafaniello/Code/manageiq-sample_locale_plugin/app/javascript/oldjs/locale/`
- [ ] Plugin is registered: `Vmdb::PluginLocaleRegistry.registered?('sample_locale_plugin')`
- [ ] Plugin domain in chain: `Vmdb::Gettext::Domains.plugin_domains['sample_locale_plugin']`
- [ ] API endpoint returns translated strings: `curl http://localhost:3000/sample_locale`
- [ ] RSpec tests pass: `bundle exec rspec spec/controllers/sample_locale_controller_spec.rb`
- [ ] JavaScript locales loaded: `window.pluginLocales['sample_locale_plugin']`