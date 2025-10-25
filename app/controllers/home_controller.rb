class HomeController < ApplicationController
   before_action :authenticate_user!
  def index
    @book = current_user.book.all
    @book
  end
end
