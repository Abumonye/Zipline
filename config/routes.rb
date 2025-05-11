Rails.application.routes.draw do
  devise_for :users, controllers: { 
    registerable: 'users/registrations',
    sessions: 'users/sessions',
    omniauth_callbacks: 'users/omniauth_callbacks' }

  resources :placeholder_in_projects
  resources :ziipline_projects do
    member do
      patch :toggle_status
    end
  end
  resources :employee_in_projects
  resources :internal_tasks
  resources :roles
  resources :clients do
    member do
      patch :toggle_status
    end
  end
  resources :timesheets
  resources :employees do
    member do
      get :utilisation
      get :update_password
    end
  end
  resources :users do
    member do
      patch :toggle_status
    end
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  get 'export/csv', to: 'csv#export', defaults: { format: :csv }
  get  'admin/edit_user_role/:id', to: 'admin#edit_user_role', as: 'edit_user_role'
  patch 'admin/update_user_role/:id', to: 'admin#update_user_role', as: 'update_user_role'
  # Defines the root path route ("/")
  root "dashboards#home"
end
