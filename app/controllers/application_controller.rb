class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  class ApplicationController < ActionController::Base
    skip_forgery_protection
  
    rescue_from InsufficientBalanceError do |_e|
      render json: { error: "残高不足" }, status: :unprocessable_entity
    end
  
    rescue_from ActiveRecord::RecordNotFound do |_e|
      render json: { error: "アカウントが存在しません" }, status: :not_found
    end
  end
end
