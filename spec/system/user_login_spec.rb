# spec/system/user_login_spec.rb
require 'rails_helper'

describe "User login", type: :system, js: true  do
  specify "allow a user to log in with valid credentials" do
    user = FactoryBot.create(:user, 
      email: "david.tennant@test.com", 
      password: "P4ssw0rd4321",
      first_name: "David",
      last_name: "Tennant"
    )

    visit "/"
    expect(page).to have_current_path(new_user_session_path)

    fill_in "Email", with: "david.tennant@test.com"
    fill_in "Password", with: "P4ssw0rd4321"
    click_button "Sign in"

    expect(page).to have_current_path(root_path)
    expect(page).to have_content("Signed in successfully.")
  end

  specify "do not allow a user to log in with invalid credentials" do
    FactoryBot.create(:user)
    
    visit "/"
    expect(page).to have_current_path(new_user_session_path)

    fill_in "Email", with: "This is not a valid email"
    fill_in "Password", with: "This is not a valid password"
    click_button "Sign in"

    expect(page).to have_current_path(new_user_session_path)
    expect(page).to have_content("Invalid Email or password.")
  end
end
