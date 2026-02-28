class UsersController < ApplicationController
  def new
    @sign_up_form = SignUpForm.new
  end

  def create
    @sign_up_form = SignUpForm.new(sign_up_form_params)
    if @sign_up_form.save
      session[:user_id] = @sign_up_form.user.id
      redirect_to posts_path, success: 'サインアップしました'
    else
      flash.now[:danger] = 'GitHubに存在するユーザー名しか登録できません'
      render :new
    end
  end

  private

  def sign_up_form_params
    params.require(:sign_up_form).permit(:email, :password, :password_confirmation, :name)
  end
end
