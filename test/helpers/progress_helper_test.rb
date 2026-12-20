require "test_helper"

class ProgressHelperTest < ActionView::TestCase
  include Layered::Ui::ProgressHelper

  test "finite bar carries its value on the progressbar and the wrapper" do
    render html: l_ui_progress(label: "Uploading", value: 40)

    assert_select "div.l-ui-progress[style=?]", "--l-ui-progress-value: 40%"
    assert_select "div.l-ui-progress:not(.l-ui-progress--indeterminate)"
    assert_select "div.l-ui-progress__track[role=progressbar][aria-label=Uploading]" \
                  "[aria-valuenow='40'][aria-valuemin='0'][aria-valuemax='100']" do
      assert_select "div.l-ui-progress__bar", 1
    end
  end

  test "percentage is relative to max" do
    render html: l_ui_progress(label: "Storage", value: 2, max: 8)

    assert_select "div.l-ui-progress[style=?]", "--l-ui-progress-value: 25%"
    assert_select "[role=progressbar][aria-valuenow='2'][aria-valuemax='8']"
  end

  test "percentage does not round up to 100 before the work is complete" do
    render html: l_ui_progress(label: "Nearly", value: 999, max: 1000, show_label: true)

    assert_select ".l-ui-progress__value", "99%"
  end

  test "value is clamped to the range" do
    render html: l_ui_progress(label: "Over", value: 150) + l_ui_progress(label: "Under", value: -5)

    assert_select "[aria-label=Over][aria-valuenow='100']"
    assert_select "[aria-label=Under][aria-valuenow='0']"
  end

  test "without a value the bar is indeterminate and has no value attributes" do
    render html: l_ui_progress(label: "Loading")

    assert_select "div.l-ui-progress.l-ui-progress--indeterminate:not([style])"
    assert_select "[role=progressbar][aria-label=Loading]:not([aria-valuenow]):not([aria-valuemax])"
  end

  test "a value of zero is finite" do
    render html: l_ui_progress(label: "Starting", value: 0)

    assert_select "div.l-ui-progress:not(.l-ui-progress--indeterminate) [aria-valuenow='0']"
  end

  test "no header by default" do
    render html: l_ui_progress(label: "Uploading", value: 40)

    assert_select ".l-ui-progress__header", 0
  end

  test "show_label renders a header hidden from assistive technology" do
    render html: l_ui_progress(label: "Uploading", value: 40, show_label: true)

    assert_select ".l-ui-progress__header[aria-hidden=true]" do
      assert_select ".l-ui-progress__label", "Uploading"
      assert_select ".l-ui-progress__value", "40%"
    end
  end

  test "show_label on an indeterminate bar omits the percentage" do
    render html: l_ui_progress(label: "Loading", show_label: true)

    assert_select ".l-ui-progress__label", "Loading"
    assert_select ".l-ui-progress__value", 0
  end

  test "size adds a modifier" do
    render html: l_ui_progress(label: "Uploading", value: 40, size: :small)

    assert_select "div.l-ui-progress.l-ui-progress--small"
  end

  test "extra options are merged onto the wrapper" do
    render html: l_ui_progress(label: "Uploading", value: 40, id: "upload", class: "mt-4", style: "color: red")

    assert_select "div#upload.l-ui-progress.mt-4[style=?]", "color: red; --l-ui-progress-value: 40%"
  end

  test "label is escaped" do
    result = l_ui_progress(label: "<b>x</b>", show_label: true)

    refute_includes result, "<b>"
  end

  test "rejects an unknown size and a non-positive max" do
    assert_raises(ArgumentError) { l_ui_progress(label: "x", size: :huge) }
    assert_raises(ArgumentError) { l_ui_progress(label: "x", value: 1, max: 0) }
  end
end
