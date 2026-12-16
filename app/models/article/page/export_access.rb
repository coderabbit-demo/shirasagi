#frozen_string_literal: true

module Article::Page::ExportAccess
  TASK_NAME_PREFIX = "article_pages_download_"
  PARAM_KEY = "article_read_access"
  ALL = "all"

  # A private read grant is limited to pages assigned to one of these groups.
  def self.for(user, site)
    return unless user && user.enabled? && site && !site.deleted?

    user = user.cms_user
    return ALL if user.cms_role_permit_any?(site, :read_other_article_pages)
    return user.group_ids if user.cms_role_permit_any?(site, :read_private_article_pages)
  end

  def self.covers?(current_access, export_access)
    # Older tasks have no recorded grant and cannot be authorized.
    return current_access == ALL if export_access == ALL
    return false unless export_access.is_a?(Array)

    current_access == ALL || (current_access.is_a?(Array) && (export_access - current_access).empty?)
  end
end
