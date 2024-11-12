module ApplicationHelper
  include Pagy::Frontend

  # Generates button tags for Turbo disable with
  # Preserve opacity-25 opacity-75 during purge
  def button_text(text = nil, disable_with: t("processing"), &block)
    text = capture(&block) if block

    tag.span(text, class: "when-enabled") +
      tag.span(class: "when-disabled") do
        render_svg("icons/spinner", styles: "animate-spin inline-block h-4 w-4 mr-2") + disable_with
      end
  end

  def disable_with(text)
    "<i class=\"far fa-spinner-third fa-spin\"></i> #{text}".html_safe
  end

  def render_svg(name, options = {})
    options[:title] ||= name.underscore.humanize
    options[:aria] = true
    options[:nocomment] = true
    options[:class] = options.fetch(:styles, "fill-current text-gray-500")

    filename = "#{name}.svg"
    inline_svg_tag(filename, options)
  end

  # fa_icon "thumbs-up", weight: "fa-solid"
  # <i class="fa-solid fa-thumbs-up"></i>
  def fa_icon(name, options = {})
    weight = options.delete(:weight) || "fa-regular"
    options[:class] = [weight, "fa-#{name}", options.delete(:class)]
    tag.i(nil, **options)
  end

  # <%= badge "Active", color: "bg-green-100 text-green-800" %>
  # <%= badge color: "bg-green-100 text-green-800", data: {controller: "tooltip", tooltip_controller_value: "Hello"} do
  #   <svg>...</svg>
  #   Active
  # <% end %>
  def badge(text = nil, options = {}, &block)
    text, options = nil, text if block
    base = options.delete(:base) || "rounded py-0.5 px-2 text-xs inline-block font-semibold leading-normal mr-2"
    color = options.delete(:color) || "bg-gray-100 text-gray-800"
    options[:class] = Array.wrap(options[:class]) + [base, color]
    tag.div(text, **options, &block)
  end

  def title(page_title)
    content_for(:title) { page_title }
  end

  def viewport_meta_tag(content: "width=device-width, initial-scale=1", turbo_native: "maximum-scale=1.0, user-scalable=0")
    full_content = [content, (turbo_native if turbo_native_app?)].compact.join(", ")
    tag.meta name: "viewport", content: full_content
  end

  def first_page?
    @pagy.page == 1
  end

  def toggle_is_active_on_or_off(is_active)
    is_active ? "off" : "on"
  end

  def resource_classes
    {
      active: {
        btn: "bg-tokanisecondary-600 border-double border-4",
        content: "right-1",
        icon: fa_icon("circle-check", class: "text-tokanisecondary-600 h-5 flex m-auto")
      },
      inactive: {
        btn: "bg-slate-200",
        content: "left-1",
        icon: fa_icon("circle-xmark", class: "text-slate-400 h-5 flex m-auto")
      }
    }
  end

  def toggle_is_active_button_for resource, path
    btn_class = resource.is_active ? resource_classes[:active][:btn] : resource_classes[:inactive][:btn]
    content_class = resource.is_active ? resource_classes[:active][:content] : resource_classes[:inactive][:content]
    icon_class = resource.is_active ? resource_classes[:active][:icon] : resource_classes[:inactive][:icon]

    button_to(
      path,
      method: :patch,
      data: {
        turbo_confirm: "Are you sure you want to turn #{resource.try(:name) || "this"} #{toggle_is_active_on_or_off(resource.is_active)}?",
        turbo: true
      },
      class: "#{btn_class} block w-14 h-8 rounded-full"
    ) do
      content_tag(:div, class: " absolute #{content_class} top-1 bg-white w-6 h-6 rounded-full transition flex") do
        icon_class
      end
    end
  end

  def upcase_tcuv(general_budget_type)
    if general_budget_type == "tcuv" || general_budget_type == "Tcuv"
      "TCUV"
    else
      general_budget_type
    end
  end

  def upcase_masn(budget_type)
    if budget_type == "masn" || budget_type == "Masn"
      "MASN"
    else
      budget_type
    end
  end

  def friendly_bool bool
    bool ? "Yes" : "No"
  end

  def mdy_date_format date
    # make this convert the time to Central Time
    date.in_time_zone("UTC").strftime("%m/%d/%y")
  end

  def to_hide_or_not_budget_type_dropdown(dropdown_for_budget, choosen_budget)
    (dropdown_for_budget == choosen_budget) ? "" : "hidden"
  end
end
