# Amjad Saef

Quarto source for Amjad’s personal website. The rendered site in `docs/` can be opened directly in a browser. GitHub Pages can serve it from the main branch’s `/docs` directory.

## Editing

Edit `index.qmd`, `research.qmd`, `blog.qmd`, or `cv.qmd`. Run `quarto preview` at the repository root to review changes, then `quarto render` to update the complete site. Commit source and rendered files together.

Keep unpublished essays in `posts/_drafts/`. Drafts are visible in this public source repository and excluded from the rendered website. To publish one, move its `.qmd` file directly into `posts/`, render the site, and commit the changes. When unpublishing an essay, also remove its previously rendered file from `docs/posts/`. Until a post is published, Home displays *More following soon!* and Blog displays *Following soon!*

For a new essay, copy the existing essay to a new filename in the drafts folder. Set its title and a publication date (YYYY-MM-DD) in front matter. Leave the date out for an undated essay. Include at least two ordinary Markdown paragraphs (an opening heading is allowed). The first paragraph becomes the preview. The second is the destination of **Continue reading**. Home shows the newest essay; Blog shows all essays, ordered by descending date, with undated entries last. Markdown formatting, LaTeX and citations are supported; bibliographic records go in `references.bib`.

## Comments

All published essays use Hakanai Connect. The public site key is configured in the article template, and each discussion is identified by the post's filename (without the HTML extension), independently of query strings or anchor links. Keep existing post filenames stable to retain their discussions. The comment widget loads only on essays, not on the home or blog listing pages.

In the [Hakanai dashboard](https://connect.hakanai.io/), set the allowed domain to `amjad-saef.github.io` and choose **Moderate everything** under site settings so guest comments wait for your approval. The service supplies spam protection and sends moderation notifications by email; you can also manage comments in its dashboard. Guest commenters need no account. The public embed key is not a private API token.

[Installation](https://connect.hakanai.io/docs/getting-started/installation) · [Moderation](https://connect.hakanai.io/docs/features/moderation) · [Spam protection](https://connect.hakanai.io/docs/features/spam-protection)
