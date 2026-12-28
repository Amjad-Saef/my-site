-- Give the essay links and stylesheet a common revision, derived from source files.
-- This avoids stale cached pages after an essay or site style changes.
local function read_file(path)
  local file = assert(io.open(path, "rb"))
  local content = file:read("*a")
  file:close()
  return content
end

local function site_version()
  local paths = {"index.qmd", "blog.qmd", "cv.qmd", "research.qmd", "teaching.qmd", "styles/site.css", "templates/page.html", "tools/essays.lua"}
  for _, name in ipairs(pandoc.system.list_directory("posts")) do
    if name:match("%.qmd$") then paths[#paths + 1] = "posts/" .. name end
  end
  for _, name in ipairs(pandoc.system.list_directory("assets")) do
    if name:match("%.svg$") then paths[#paths + 1] = "assets/" .. name end
  end
  table.sort(paths)
  local parts = {}
  for _, path in ipairs(paths) do
    parts[#parts + 1] = path .. ":" .. pandoc.utils.sha1(read_file(path))
  end
  return pandoc.utils.sha1(table.concat(parts, "\n")):sub(1, 12)
end

-- Each preview comes from its essay's first paragraph, including inline formatting.
local function list_posts(div, revision)
  if not div.classes:includes("post-list") then return end
  local posts = {}
  local selected = div.attributes.selected
  for _, name in ipairs(pandoc.system.list_directory("posts")) do
    if name:match("%.qmd$") and (not selected or name == selected) then
      local file = assert(io.open("posts/" .. name))
      local source = file:read("*a")
      file:close()
      local post = pandoc.read(source, "markdown+yaml_metadata_block")
      local opening
      for _, block in ipairs(post.blocks) do
        if block.t == "Para" then
          opening = block
          break
        end
      end
      assert(opening, name .. " must contain a paragraph")
      table.insert(posts, {
        name = name, title = assert(post.meta.title), opening = opening,
        date = post.meta.date and pandoc.utils.stringify(post.meta.date) or ""
      })
    end
  end
  if #posts == 0 then
    return pandoc.Para({pandoc.Emph(div.attributes["empty-message"] or "Following soon!")})
  end
  table.sort(posts, function(a, b)
    if a.date == b.date then return a.name < b.name end
    return a.date > b.date
  end)
  local items = div.content
  local limit = tonumber(div.attributes.limit) or #posts
  for i = 1, math.min(limit, #posts) do
    local post = posts[i]
    local url = "posts/" .. post.name:gsub("%.qmd$", ".html") .. "?v=" .. revision
    local blocks = pandoc.List({
      pandoc.Header(2, {pandoc.Link(post.title, url)}, pandoc.Attr("", {"essay-title"}))
    })
    if post.date ~= "" then
      blocks:insert(pandoc.Para({pandoc.Span(post.date, pandoc.Attr("", {"date"}))}))
    end
    blocks:insert(post.opening)
    blocks:insert(pandoc.Para({pandoc.Link("Continue reading", url .. "#paragraph-two", "", pandoc.Attr("", {"read"}))}))
    items:insert(pandoc.Div(blocks, pandoc.Attr("", {"post-preview"})))
  end
  return items
end

function Pandoc(doc)
  local revision = site_version()
  doc.meta["site-version"] = pandoc.MetaString(revision)
  local function version_post_link(link)
    if link.target:match("^https://amjad%-saef%.github%.io/my%-site/posts/[^?#]+%.html$") then
      link.target = link.target .. "?v=" .. revision
    end
    return link
  end
  if doc.meta.story then
    local count = 0
    for i, block in ipairs(doc.blocks) do
      if block.t == "Para" then
        count = count + 1
        if count == 2 then
          doc.blocks[i] = pandoc.Div({block}, pandoc.Attr("paragraph-two"))
          return doc:walk({Link = version_post_link, Image = function(img)
            if img.src:match("^%.%./assets/") and not img.src:find("?", 1, true) then
              img.src = img.src .. "?v=" .. revision
            end
            return img
          end})
        end
      end
    end
    error("An essay needs a second paragraph for Continue reading.")
  end
  local function version_raw_link(el)
    if el.format == "html" then
      el.text = el.text:gsub('href="blog%.html"', 'href="blog.html?v=' .. revision .. '"')
    end
    return el
  end
  return doc:walk({
    Div = function(div) return list_posts(div, revision) end,
    RawInline = version_raw_link,
    RawBlock = version_raw_link
  }):walk({Link = version_post_link})
end
