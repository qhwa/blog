defmodule Blog.Posts do
  alias Blog.Core.Post

  for app <- ~w[makeup makeup_elixir makeup_c makeup_html]a do
    Application.ensure_all_started(app)
  end

  posts_dir = Application.compile_env(:blog, :posts_dir)

  @external_resource Path.join(posts_dir, "info.txt")

  @posts_glob Path.join(posts_dir, "/**/*.md")

  paths =
    @posts_glob
    |> Path.wildcard()
    |> Enum.sort(:desc)

  # `@external_resource` only tracks files that already existed at compile
  # time, so new posts would not trigger a recompile. Recompile whenever the
  # set of post files changes.
  @paths_hash :erlang.md5(paths)

  def __mix_recompile__? do
    @posts_glob
    |> Path.wildcard()
    |> Enum.sort(:desc)
    |> :erlang.md5() != @paths_hash
  end

  posts =
    for path <- paths do
      @external_resource path

      Post.parse_file!(path)
    end

  @posts Enum.sort_by(posts, & &1.date, {:desc, Date})

  def all, do: @posts

  def all_with_tag(tag),
    do: @posts |> Enum.filter(&Enum.member?(&1.tags, tag))

  def get(id),
    do: @posts |> Enum.find(&(&1.id == id))
end
