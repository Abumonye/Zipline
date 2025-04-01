Rails.application.routes.draw do
  resources :ziipline_projects
  resources :internal_tasks
  resources :roles
  resources :clients
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Defines the root path route ("/")
  root "pages#home"
end
