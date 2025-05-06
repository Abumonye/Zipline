require 'csv'

# Generates a CSV file of:
# Total value of billable hours per project in a given timeframe
# Total number of billable hours per project in a given timeframe
# Total value of billable hours per client in a given timeframe
# Total number of billable hours per role per project in a given timeframe
# Total value of billable hours per role per project in a given timeframe
# This is formated into ONE CSV file where every row has a type and category
class FinanceReportExporter
  def initialize(start_date: 1.month.ago.midnight)
    @start_date = start_date
  end

  def to_csv
    CSV.generate(headers: true) do |csv|
      csv << ["Type", "Category", "Name", "Hours", "Value"]
      
      Client.includes(ziipline_projects: :timesheets).each do |client|
        add_client_rows(csv, client)
        client.ziipline_projects.each do |project|
          add_project_rows(csv, client, project)
          add_resource_type_rows(csv, project)
        end
      end
    end
  end

  private

  def add_client_rows(csv, client)
    csv << [
      "Client",
      client.name,
      client.name,
      client.billable_hours(timeframe: @start_date),
      client.billable_value(timeframe: @start_date)
    ]
  end

  def add_project_rows(csv, client, project)
    csv << [
      "Project",
      client.name,
      project.project_name,
      project.billable_hours(timeframe: @start_date),
      project.billable_value(timeframe: @start_date)
    ]
  end

  def add_resource_type_rows(csv, project)
    Role.all.each do |role|
      csv << [
        "Resource",
        project.project_name,
        role.name,
        project.billable_hours_by_role(role, timeframe: @start_date),
        project.billable_value_by_role(role, timeframe: @start_date)
      ]
    end
  end
end
