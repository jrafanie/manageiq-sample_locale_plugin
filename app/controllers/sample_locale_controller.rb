class SampleLocaleController < ApplicationController
  def index
    # Example translatable strings
    @welcome_message = _("Welcome to the Sample Locale Plugin")
    @description = _("This plugin demonstrates separate translation management")

    # Example with pluralization
    item_count = params[:count].to_i || 5
    @items_message = n_("You have %{count} item", "You have %{count} items", item_count) % {:count => item_count}

    render json: {
      welcome: @welcome_message,
      description: @description,
      items: @items_message
    }
  end

  def about
    render json: {
      plugin_name: _("Sample Locale Plugin"),
      version: ManageIQ::SampleLocalePlugin::VERSION,
      purpose: _("Demonstrates plugin-specific translation management")
    }
  end
end
