module TimesheetHelper
  def display_date(date)
    "#{date.day} #{Date::ABBR_MONTHNAMES[date.month]} #{date.year}"
  end
end