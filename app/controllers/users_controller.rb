class UsersController < ApplicationController
  # GET /users/search?name=alice
  def search
    users = User.where("name = '#{params[:name]}'")
    render json: users.map { |user| { id: user.id, name: user.name } }
  end
end
