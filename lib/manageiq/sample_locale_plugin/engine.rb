module ManageIQ
  module SampleLocalePlugin
    class Engine < ::Rails::Engine
      isolate_namespace ManageIQ::SampleLocalePlugin

      config.autoload_paths << root.join('lib').to_s

      def self.vmdb_plugin?
        true
      end

      def self.plugin_name
        _('ManageIQ Sample Locale Plugin')
      end

      def self.init_loggers
        $sample_locale_plugin_log ||= Vmdb::Loggers.create_logger("sample_locale_plugin.log")
      end

      def self.apply_logger_config(config)
        Vmdb::Loggers.apply_config_value(config, $sample_locale_plugin_log, :level_sample_locale_plugin)
      end
    end
  end
end
