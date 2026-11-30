class Admin::BaseController < ApplicationController
  before_action :require_login!, :require_admin!        # розмежування прав на рівні контролера
  layout "admin"
end
