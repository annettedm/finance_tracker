module ApplicationHelper
  def bootstrap_for(flash_type)
    case flash_type.to_sym
    when :notice, :success
      "alert-success"
    when :alert, :error
      "alert-danger"
    when :warning
      "alert-warning"
    else
      "alert-info"
    end
  end
end
