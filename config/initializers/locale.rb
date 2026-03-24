# Register plugin with PluginLocaleRegistry service
Rails.application.config.after_initialize do
  plugin_name = 'sample_locale_plugin'
  locale_path = ManageIQ::SampleLocalePlugin::Engine.root.join('locale').to_s
  # Use oldjs/locale to match ui-classic webpack structure
  js_locale_path = ManageIQ::SampleLocalePlugin::Engine.root.join('app/javascript/oldjs/locale').to_s

  # Register with the centralized registry service
  # The registry handles FastGettext domain registration automatically
  Vmdb::PluginLocaleRegistry.register(
    plugin_name,
    locale_path,
    js_locale_path
  )

  Rails.logger.info("Registered #{plugin_name} with PluginLocaleRegistry")
end
