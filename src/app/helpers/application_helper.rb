module ApplicationHelper
  NavSection = Data.define(:title, :links)

  # Top navigation: one dropdown per feature, filtered by the current user's
  # permissions. Each link is a [label, path] pair.
  def navigation_sections
    sections = []

    if policy(:generator).index?
      sections << section(:generator, [[t("views.generator.index.link"), test_server_generator_path],
                                       [t("views.generator.xhr.link"), test_server_generator_xhr_path]])
    end

    sections << section(:string, [[t("views.string.index.link"), test_server_string_path]] +
                                 action_links(:string, %i[plain random eicar sleep]))
    sections << section(:streaming, [[t("views.streaming.index.link"), test_server_streaming_path]] +
                                    action_links(:streaming, %i[plain random eicar]))
    sections << section(:static, [[t("views.static.index.link"), static_path],
                                  [t("views.static.plain.title"), "/static/plain.html"]])
    sections << section(:reflectors, [
      [t("views.reflectors.index.link"), test_server_reflectors_path],
      [t("views.reflectors_client_ip_address.title"), test_server_reflectors_client_ip_address_path],
      [t("views.reflectors_request_headers.title"), test_server_reflectors_request_headers_path],
      [t("views.reflectors_request_body.title"), test_server_reflectors_request_body_path],
      [t("views.reflectors_params.title"), test_server_reflectors_params_path]
    ])
    sections << section(:file_uploader, [[t("views.file_uploader.index.link"), test_server_file_uploader_path],
                                         [t("views.file_uploader.upload.link"), test_server_file_uploader_upload_path]])

    downloads = [[t("views.file_downloads.index.link"), test_server_file_downloads_path]]
    if policy(TestServer::FileDownload).new?
      downloads << [t("views.file_downloads.form.link"), new_test_server_file_download_path]
    end
    sections << section(:file_downloads, downloads)

    sections << section(:active_content, [
      [t("views.active_content.index.link"), test_server_active_content_path],
      [t("views.active_content.javascript.title"), test_server_active_content_javascript_path]
    ])

    if policy(:meta_information).index?
      sections << section(:meta_information, [
        [t("views.meta_information.index.link"), test_server_meta_information_index_path],
        [t("views.whois_requests.new.link"), new_test_server_whois_request_path],
        [t("views.dns_requests_host_name.new.link"), new_test_server_dns_requests_host_name_path],
        [t("views.dns_requests_ip_address.new.link"), new_test_server_dns_requests_ip_address_path]
      ])
    end

    sections
  end

  private

  def section(key, links)
    NavSection.new(title: t("views.#{key}.link"), links: links)
  end

  def action_links(key, actions)
    actions.map { |a| [t("views.#{key}.#{a}.link"), public_send("test_server_#{key}_#{a}_path")] }
  end
end
