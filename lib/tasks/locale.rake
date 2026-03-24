# Locale tasks for ManageIQ::SampleLocalePlugin
# Uses core Vmdb::PluginLocaleTasks for reusable functionality

namespace :sample_locale_plugin do
  namespace :locale do
    desc "Extract strings for SampleLocalePlugin"
    task :update => :environment do
      require Rails.root.join("lib", "tasks", "plugin_locale_tasks")

      # Define gettext helper methods for this plugin
      # This follows the pattern in ManageIQ's lib/tasks/locale.rake
      @domain = 'sample_locale_plugin'
      @engine_root = ManageIQ::SampleLocalePlugin::Engine.root

      # Customize gettext methods for this plugin
      # These methods are called by the gettext:find task
      namespace :gettext do
        def locale_path
          @engine_root.join('locale').to_s
        end

        def files_to_translate
          Dir.glob("#{@engine_root}/{app,lib,config}/**/*.{rb,erb,haml,slim,rhtml,js,jsx}").sort
        end

        def text_domain
          @domain
        end
      end

      Vmdb::PluginLocaleTasks.extract_strings(
        'sample_locale_plugin',
        ManageIQ::SampleLocalePlugin::Engine.root
      )
    end

    desc "Convert PO to JSON for SampleLocalePlugin"
    task :po_to_json => :environment do
      require Rails.root.join("lib", "tasks", "plugin_locale_tasks")

      Vmdb::PluginLocaleTasks.po_to_json(
        'sample_locale_plugin',
        ManageIQ::SampleLocalePlugin::Engine.root
      )
    end
  end
end
