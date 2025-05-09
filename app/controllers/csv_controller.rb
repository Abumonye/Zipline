require 'csv'

class CsvController < ApplicationController
  before_action :authorize_admin_finance_manager!

  # GET /export/csv
  def export
    period_days = params[:days]&.to_i || 30
    start_date = period_days.days.ago.midnight

    csv_data = FinanceReportExporter.new(start_date: start_date).to_csv

    respond_to do |format|
      format.csv do
        send_data csv_data,
          type: 'text/csv',
          filename: "finance_report_#{start_date.to_date}_to_#{Date.today}.csv",
          disposition: 'attachment'
      end
    end
  end

  private
    def authorize_admin_finance_manager!
      unless (current_user.access == "admin") || (current_user.access == "finance") || (current_user.access == "manager")
        redirect_to root_path(), alert: "Failure - You are not authorized to perform this action."
      end
    end
end
