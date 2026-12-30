require "test_helper"

class HeaderHelperTest < ActionView::TestCase
  include Layered::Ui::HeaderHelper

  setup do
    @app_name = Layered::Ui.app_name
    Layered::Ui.app_name = nil
  end

  teardown { Layered::Ui.app_name = @app_name }

  test "the app's name comes from the Rails module until one is set" do
    assert_equal "Dummy", l_ui_app_name

    Layered::Ui.app_name = "Just Wearables"
    assert_equal "Just Wearables", l_ui_app_name
  end

  test "the header shows the app's name when it has no logo" do
    without_logo_files
    render "layouts/layered_ui/brand"

    assert_select "a[href='/'][aria-label='Dummy home']" do
      assert_select ".l-ui-header__name", text: "Dummy", count: 2
      assert_select "img", count: 0
    end
  end

  test "the header shows the app's logo and icon when it has them" do
    render "layouts/layered_ui/brand"

    assert_select "img.l-ui-header__logo", count: 2
    assert_select "img.l-ui-header__icon", count: 2
    assert_select ".l-ui-header__name", count: 0
  end

  test "only a logo file that exists is used" do
    assert_includes l_ui_logo_image(:light), "logo_light"
    assert_nil l_ui_logo_image(:missing)
  end

  test "a theme without a logo falls back to the name" do
    without_logo_files
    view.content_for(:l_ui_logo_light, "logo")
    render "layouts/layered_ui/brand"

    assert_select ".l-ui-header__name--light", count: 0
    assert_select ".l-ui-header__name--dark", text: "Dummy"
  end

  test "a page without a title takes the app's name" do
    render "layouts/layered_ui/head"
    assert_select "title", text: "Dummy"
  end

  private

  def without_logo_files
    view.define_singleton_method(:l_ui_logo_image) { |_theme| nil }
  end
end
