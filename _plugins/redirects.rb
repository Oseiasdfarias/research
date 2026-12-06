# Generates one redirect page per entry of _data/redirects.yml, in the language
# being built. jekyll-polyglot builds once per language and moves non-default
# pages under /<lang>/, so each old address works in English and Portuguese.
module SiteRedirects
  class Generator < Jekyll::Generator
    safe true
    priority :low

    def generate(site)
      lang = site.respond_to?(:active_lang) ? site.active_lang : site.config["lang"]
      default = site.config["default_lang"] || lang
      prefix = lang == default ? "" : "/#{lang}"
      (site.data["redirects"] || {}).each do |from, anchor|
        page = Jekyll::PageWithoutAFile.new(site, site.source, from, "index.html")
        page.data.merge!(
          "layout" => "redirect",
          "lang" => lang,
          "permalink" => from,
          "sitemap" => false,
          "target" => "#{site.baseurl}#{prefix}/##{anchor}"
        )
        site.pages << page
      end
    end
  end
end
