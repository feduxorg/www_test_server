module TestServer
  # Renders breadcrumbs as <li class="ts-breadcrumb-item"> elements.
  class BreadcrumbBuilder < BreadcrumbsOnRails::Breadcrumbs::Builder
    def render
      @elements.map { |element| render_element(element) }.join.html_safe
    end

    def render_element(element)
      name = compute_name(element)
      content = if element.path.nil?
                  name
                else
                  @context.link_to_unless_current(name, compute_path(element), element.options)
                end

      @context.content_tag(:li, content, class: "ts-breadcrumb-item")
    end
  end
end
