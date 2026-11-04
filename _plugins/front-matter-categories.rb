# frozen_string_literal: true

require "yaml"

# Posts live in subdirectories such as _posts/notes/spring/, and Jekyll
# turns those directory names into categories. Keep only the categories
# written in front matter so the category pages stay 读书笔记 → 书名.
Jekyll::Hooks.register :documents, :post_read do |doc|
  next unless doc.respond_to?(:collection) && doc.collection.label == "posts"

  content = File.read(doc.path)
  next unless content.start_with?("---")

  yaml = content.split(/^---\s*$/, 3)[1]
  data = YAML.safe_load(yaml) || {}
  next unless data["categories"]

  categories = Array(data["categories"])
  doc.data["categories"] = categories
  doc.instance_variable_set(:@categories, categories)
end
