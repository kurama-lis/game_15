# Контроллер для самостоятельной регистрации
class RegistrationsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:new, :create]

  # Форма регистрации
  def new
    @user = User.new
  end

  # Создание нового пользователя
  def create
    @user = User.new(user_params)

    if @user.save
      # Автоматический вход после регистрации
      session[:user_id] = @user.id
      redirect_to games_path, notice: "Регистрация успешна! Добро пожаловать!"
    else
      # Формируем красивое flash-сообщение об ошибке
      error_messages = []

      if @user.errors[:nickname].any?
        error_messages << "Никнейм '#{@user.nickname}' уже занят"
      end

      if @user.errors[:password].any?
        error_messages << "Пароль: #{@user.errors[:password].first}"
      end

      flash[:alert] = error_messages.join(". ")
      redirect_to root_path
    end
  end

  private

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation, :nickname)
  end
end