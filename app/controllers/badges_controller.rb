class BadgesController < ApplicationController
  before_action :require_login, except: [:index, :show]
  before_action :require_admin, only: [:new, :create, :edit, :update, :destroy]
  before_action :set_badge, only: [:show, :edit, :update, :destroy]

  def index
    @badges = Badge.all.order(:name)
  end

  def show
    @users_with_badge = @badge.user_badges.includes(:user).order(awarded_at: :desc)
  end

  def new
    @badge = Badge.new
  end

  def create
    @badge = Badge.new(badge_params)

    if @badge.save
      flash[:notice] = "Badge created successfully!"
      redirect_to @badge
    else
      flash.now[:alert] = "There was an error creating the badge."
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @badge.update(badge_params)
      flash[:notice] = "Badge updated successfully!"
      redirect_to @badge
    else
      flash.now[:alert] = "There was an error updating the badge."
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @badge.destroy
    flash[:notice] = "Badge deleted successfully."
    redirect_to badges_path
  end

  private

  def set_badge
    @badge = Badge.find(params[:id])
  end

  def require_admin
    unless current_user&.is_admin?
      flash[:alert] = "You must be an administrator to perform this action."
      redirect_to badges_path
    end
  end

  def badge_params
    params.require(:badge).permit(:name, :description)
  end
end
