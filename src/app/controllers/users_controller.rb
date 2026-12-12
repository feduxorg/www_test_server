class UsersController < ApplicationController
  before_action :authenticate_user!
  before_action :set_user, only: %i[show edit update destroy toggle_approve toggle_removable]

  add_breadcrumb I18n.t("views.root.link"), :root_path
  add_breadcrumb I18n.t("views.users.link"), :users_path

  # GET /users
  def index
    authorize User
    @users = User.all_but_anonymous.includes(:role).order(:email)
  end

  # GET /users/1
  def show
    add_breadcrumb @user.email
  end

  # GET /users/new
  def new
    @user = User.new
    authorize @user
  end

  # GET /users/1/edit
  def edit; end

  # PATCH /users/approve/:id
  def toggle_approve
    return refuse("Cannot modify anonymous") if @user.anonymous?
    return refuse("Cannot unapprove last admin user") if @user.approved? && @user.last_admin?

    @user.toggle_approve
    @user.save!

    redirect_back_or_to users_path, status: :see_other
  end

  # PATCH /users/removable/:id
  def toggle_removable
    return refuse("Cannot modify anonymous") if @user.anonymous?

    @user.toggle_removable
    @user.save!

    redirect_back_or_to users_path, status: :see_other
  end

  # POST /users
  def create
    @user = User.new(user_params)
    authorize @user

    if @user.save
      redirect_to @user, notice: "User was successfully created.", status: :see_other
    else
      render :new, status: :unprocessable_content
    end
  end

  # PATCH/PUT /users/1
  def update
    if @user.update(user_params)
      redirect_to @user, notice: "User was successfully updated.", status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  # DELETE /users/1
  #
  # Files uploaded by the user are handed over to the anonymous user.
  def destroy
    return refuse("Cannot delete last admin user") if @user.last_admin?
    return refuse("Cannot modify anonymous") if @user.anonymous?

    User.transaction do
      @user.file_downloads.update_all(user_id: User.anonymous&.id)
      @user.destroy!
    end

    redirect_to users_path, notice: "User was successfully destroyed.", status: :see_other
  end

  private

  def set_user
    @user = User.find(params[:id])
    authorize @user
  end

  def refuse(message)
    redirect_back_or_to users_path, alert: message, status: :see_other
  end

  def user_params
    permitted = parameter_sanitizer.use(params).fetch(:user, {})
    permitted = permitted.except(:password) if permitted[:password].blank?
    permitted
  end

  def parameter_sanitizer
    TestServer::PermittedParams::UsersParameterSanitizer.new
  end
end
