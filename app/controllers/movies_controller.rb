class MoviesController < ApplicationController
  before_action :set_movie, only: %i[ show edit update destroy ]

  # GET /movies or /movies.json
  def index
    @all_ratings = Movie.all_ratings

    sort = params[:sort_by].presence || session[:sort_by]
    @sort_by = sort if %w[title release_date].include?(sort)

    # Unchecked boxes are absent from a GET form. A fresh form submission
    # with no ratings clears the previous filter, unlike a return visit.
    ratings = if params.key?(:ratings)
                params[:ratings]
              elsif !params.key?(:filter) && !params.key?(:commit)
                session[:ratings]
              end
    selected = ratings.respond_to?(:keys) ? ratings.keys : Array(ratings)
    @ratings_to_show = (@all_ratings & selected.map { |rating| rating.to_s.upcase }).presence || @all_ratings
    @rating_params = @ratings_to_show.index_with { "1" }

    session[:ratings] = @ratings_to_show
    session[:sort_by] = @sort_by
    filter = @ratings_to_show unless @ratings_to_show == @all_ratings
    @movies = Movie.with_ratings(filter, @sort_by)
  end

  # GET /movies/1 or /movies/1.json
  def show
  end

  # GET /movies/new
  def new
    @movie = Movie.new
  end

  # GET /movies/1/edit
  def edit
  end

  # POST /movies or /movies.json
  def create
    @movie = Movie.new(movie_params)

    respond_to do |format|
      if @movie.save
        format.html { redirect_to @movie, notice: "Movie was successfully created." }
        format.json { render :show, status: :created, location: @movie }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @movie.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /movies/1 or /movies/1.json
  def update
    respond_to do |format|
      if @movie.update(movie_params)
        format.html { redirect_to @movie, notice: "Movie was successfully updated." }
        format.json { render :show, status: :ok, location: @movie }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @movie.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /movies/1 or /movies/1.json
  def destroy
    @movie.destroy!

    respond_to do |format|
      format.html { redirect_to movies_path, status: :see_other, notice: "Movie was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private
    def set_movie
      @movie = Movie.find(params[:id])
    end

    def movie_params
      params.require(:movie).permit(:title, :rating, :description, :release_date)
    end
end