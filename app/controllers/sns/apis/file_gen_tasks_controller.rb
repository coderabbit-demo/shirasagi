class Sns::Apis::FileGenTasksController < ApplicationController
  include Sns::BaseFilter

  model SS::FileGenTask

  private

  def set_item
    @item ||= @model.where(user_id: @cur_user).find(params[:id])
  end

  def authorize_article_export
    return unless @item.name.start_with?(Article::Page::ExportAccess::TASK_NAME_PREFIX)

    site = Cms::Site.where(id: @item.site_id).first
    access = @item.params&.[](Article::Page::ExportAccess::PARAM_KEY)
    current_access = Article::Page::ExportAccess.for(@cur_user, site)
    raise SS::ForbiddenError unless Article::Page::ExportAccess.covers?(current_access, access)
  end

  public

  def download
    set_item
    raise SS::NotFoundError if @item.state != @model::STATE_COMPLETED
    authorize_article_export
    raise SS::NotFoundError unless File.exist?(@item.generated_file_path)
    raise SS::NotFoundError if File.size(@item.generated_file_path) <= 0

    type = SS::MimeType.find(@item.file_format)
    ss_send_file @item.generated_file_path, type: type, filename: @item.public_filename,
                 disposition: :attachment, x_sendfile: true
  end
end
