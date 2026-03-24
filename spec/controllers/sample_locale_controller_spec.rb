require 'rails_helper'

RSpec.describe SampleLocaleController, :type => :controller do
  describe "GET #index" do
    it "returns translated welcome message" do
      get :index
      json = JSON.parse(response.body)

      expect(json['welcome']).to eq("Welcome to the Sample Locale Plugin")
      expect(json['description']).to eq("This plugin demonstrates separate translation management")
    end

    it "handles pluralization correctly for singular" do
      get :index, :params => { :count => 1 }
      json = JSON.parse(response.body)
      expect(json['items']).to eq("You have 1 item")
    end

    it "handles pluralization correctly for plural" do
      get :index, :params => { :count => 5 }
      json = JSON.parse(response.body)
      expect(json['items']).to eq("You have 5 items")
    end

    it "handles pluralization correctly for zero" do
      get :index, :params => { :count => 0 }
      json = JSON.parse(response.body)
      expect(json['items']).to eq("You have 0 items")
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

  describe "translation domain" do
    it "uses plugin-specific translations" do
      # Verify that the plugin's translation domain is registered
      expect(Vmdb::PluginLocaleRegistry.registered?('sample_locale_plugin')).to be true
    end

    it "has correct locale path registered" do
      locale_path = Vmdb::PluginLocaleRegistry.locale_path_for('sample_locale_plugin')
      expect(locale_path).to be_present
      expect(File.directory?(locale_path)).to be true
    end
  end
end
