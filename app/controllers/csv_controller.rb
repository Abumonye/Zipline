require 'csv'

class CsvController < ApplicationController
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
end
