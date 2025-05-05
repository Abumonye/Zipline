Rails.application.routes.draw do
  devise_for :users, controllers: { 
    registerable: 'users/registrations',
    sessions: 'users/sessions',
    omniauth_callbacks: 'users/omniauth_callbacks' }

  resources :placeholder_in_projects
  resources :ziipline_projects
  resources :employee_in_projects
  resources :internal_tasks
  resources :roles
  resources :clients
  resources :timesheets
  resources :employees do
    member do
      get :utilisation
    end
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  get 'export/csv', to: 'csv#export', defaults: { format: :csv }

  # Defines the root path route ("/")
  root "pages#home"
end
