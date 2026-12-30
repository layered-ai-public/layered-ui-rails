require "test_helper"

class IconHelperTest < ActionView::TestCase
  include Layered::Ui::IconHelper

  test "renders a masked icon that ships with the gem, hidden from screen readers" do
    icon = Nokogiri::HTML5.fragment(l_ui_icon("home")).at_css("span")

    assert_equal %w[l-ui-icon l-ui-icon--mask l-ui-icon--sm], icon["class"].split
    assert_match %r{\A--l-ui-icon-src: url\("[^"]*/layered_ui/icon_home[^"]*\.svg"\)\z}, icon["style"]
    assert_equal "true", icon["aria-hidden"]
    assert_equal "home", icon["data-icon"]
  end

  test "every icon that ships has a stylesheet rule, for apps that block inline styles" do
    css = Layered::Ui::Engine.root.join("app/assets/tailwind/layered_ui/engine.css").read
    files = Layered::Ui::Engine.root.glob("app/assets/images/layered_ui/icon_*.svg").map { |file| file.basename(".svg").to_s }

    (files - %w[icon_light icon_dark]).each do |file|
      assert_includes css, %([data-icon="#{file.delete_prefix("icon_")}"] { --l-ui-icon-src: url('layered_ui/#{file}.svg'); })
    end
  end

  test "takes any asset path" do
    assert_match %r{url\(&quot;[^&]*/icon_puzzle[^&]*\.svg}, l_ui_icon("icon_puzzle.svg")
  end

  test "takes a name with a dot in it" do
    assert_includes l_ui_icon("node.js"), "layered_ui/icon_node.js.svg"
  end

  test "keeps a caller's size, classes, styles and data" do
    icon = Nokogiri::HTML5.fragment(l_ui_icon("close", size: :md, class: "mine", style: "display: none;", data: { role: "x" })).at_css("span")

    assert_includes icon["class"].split, "l-ui-icon--md"
    assert_includes icon["class"].split, "mine"
    assert_match(/; display: none;\z/, icon["style"])
    assert_equal "x", icon["data-role"]
  end

  test "leaves the size out when it's nil" do
    assert_no_match(/l-ui-icon--sm/, l_ui_icon("home", size: nil))
  end
end
