# spec/features/profile_page_spec.rb
require 'rails_helper'

describe 'Viewing the profile page and editing details', type: :feature do
  specify 'I can edit user details' do
    user = FactoryBot.create(:user)
    login_as user

    visit '/employees/' + user.id.to_s

    click_on 'Edit'
    expect(page).to have_current_path(edit_employee_path(user.id))

    fill_in 'First name', with: 'Peter'
    fill_in 'Last name', with: 'Capaldi'
    
    click_button 'Save'

    expect(page).to have_content('User was successfully updated.')
  end
end
