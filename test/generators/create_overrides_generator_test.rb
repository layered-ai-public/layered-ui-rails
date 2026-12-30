require "test_helper"
require "rails/generators/test_case"
require "generators/layered/ui/create_overrides_generator"

class CreateOverridesGeneratorTest < Rails::Generators::TestCase
  tests Layered::Ui::Generators::CreateOverridesGenerator
  destination Rails.root.join("tmp/generators")
  setup :prepare_destination

  test "creates overrides file" do
    run_generator
    assert_file "app/assets/tailwind/layered_ui_overrides.css" do |content|
      assert_match "--l-ui-hue", content
      assert_match "--l-ui-chroma", content
      assert_match "--accent", content
      assert_match "Tier 1", content
      assert_match "Tier 2", content
      assert_match "Tier 3", content
      assert_match ".l-ui-header__logo", content
      assert_match ".l-ui-header__icon", content
    end
  end

  test "skips if overrides file already exists" do
    FileUtils.mkdir_p File.join(destination_root, "app/assets/tailwind")
    File.write File.join(destination_root, "app/assets/tailwind/layered_ui_overrides.css"), "/* existing */"

    output = Dir.chdir(destination_root) { run_generator }
    assert_match(/already exists/, output)
    assert_file "app/assets/tailwind/layered_ui_overrides.css", /existing/
  end

  test "regenerates over an existing file with --force" do
    FileUtils.mkdir_p File.join(destination_root, "app/assets/tailwind")
    File.write File.join(destination_root, "app/assets/tailwind/layered_ui_overrides.css"), "/* existing */"

    Dir.chdir(destination_root) { run_generator ["--force"] }
    assert_file "app/assets/tailwind/layered_ui_overrides.css" do |content|
      refute_match(/existing/, content)
      assert_match "--l-ui-hero-image", content
      assert_match "--l-ui-tint-1-border", content
    end
  end
end
