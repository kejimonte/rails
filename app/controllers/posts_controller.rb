class PostsController < ApplicationController
  before_action :require_login, only: %i[new create]

  def index
    @posts = Post.includes(:user, :comments, :tags)

    if params[:tag].present?
      @posts = @posts.joins(:tags)
                    .where(tags: { name: params[:tag] })
    end

    if params[:post].present?
      @posts = @posts.where(
        "posts.title LIKE :keyword OR posts.body LIKE :keyword",
        keyword: "%#{params[:post]}%"
      )
    end

    if params[:comment].present?
      @posts = @posts.joins(:comments)
                    .where("comments.body LIKE ?", "%#{params[:comment]}%")
    end

    if params[:user].present?
      @posts = @posts.joins(user: :profile)
                    .where("profiles.name LIKE ?", "%#{params[:user]}%")
    end

    @posts = @posts.page(params[:page]).distinct
  end

  def new
    @post = Post.new
  end

  def create
    @post = current_user.posts.new(post_params)
    if @post.save
      save_tags
      redirect_to post_path(@post), success: 'ポストを作成しました'
    else
      flash.now[:danger] = 'ポストを作成できませんでした'
      render :new
    end
  end

  def show
    @post = Post.find(params[:id])
    @comment = Comment.new
  end

  def edit
    @post = current_user.posts.find(params[:id])
    @post.tag_names = @post.tags.pluck(:name).join('_')
  end

  def update
    @post = current_user.posts.find(params[:id])
    if @post.update(post_params)
      save_tags
      redirect_to post_path(@post), success: 'ポストを更新しました'
    else
      flash.now[:danger] = 'ポストを更新できませんでした'
      render :edit
    end
  end

  def destroy
    @post = current_user.posts.find(params[:id])
    @post.destroy!
    redirect_to posts_path, success: 'ポストを削除しました'
  end

  private

  def post_params
    params.require(:post).permit(:title, :body, :tag_names)
  end

  def save_tags
    tag_names = @post.tag_names.to_s.split(",").map(&:strip).uniq
    @post.tags.destroy_all
    tag_names.each do |name|
      tag = Tag.find_or_create_by(name: name)
      @post.tags << tag
    end
  end
end
