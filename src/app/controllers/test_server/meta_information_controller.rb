module TestServer
  class MetaInformationController < ApplicationController
    before_action :authenticate_user!

    add_breadcrumb I18n.t("views.root.link"), :root_path

    def index
      authorize :meta_information, :index?
    end
  end
end
