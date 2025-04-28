require 'csv'

class CsvController < ApplicationController
  # GET export/csv
  def export
    @users = User.all

    @period_days = 30 # TODO make this adjustable
    @cutoff = @period_days.days.ago
  
    respond_to do |format|
      format.csv do
        csv_data = CSV.generate do |csv|
          csv << ['First name', 'Last name', 'Hours', 'Billed Hours', 'Utilisation', 'Payout']
          @users.each do |user|
            csv << [
              user.first_name,
              user.last_name,
              calculate_hours(user),
              calculate_billed_hours(user),
              calculate_utilisation(user),
              calculate_payout(user)
            ]
          end
        end
      
        send_data csv_data, 
          type: 'text/csv', 
          disposition: 'attachment; filename=data.csv'
      end
    end
  end

  private
  def calculate_hours(user)
    return 0 if user.available_hours.nil?

    (@period_days % 7) * user.available_hours
  end

  def calculate_billed_hours(user)
    filtered_timesheets = user.timesheets.where('date >= ?', @cutoff)
    return filtered_timesheets.map { |t| t.time_spent }.sum
  end

  def calculate_payout(user)
    return 0 if user.role.nil?

    return calculate_billed_hours(user) * user.role.hourly_rate
  end

  def calculate_utilisation(user)
    billed_hours = calculate_billed_hours(user)
    hours = calculate_hours(user)

    return 0 if billed_hours == 0 || hours == 0
    return (billed_hours / hours) * 100 
  end
end
