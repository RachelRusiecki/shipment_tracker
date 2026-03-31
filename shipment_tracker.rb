require 'bundler/setup'
require 'bcrypt'
require 'sinatra'
require 'sinatra/reloader'
require 'tilt/erubis'

require_relative 'database_persistence'

configure do
  enable :sessions
  set :session_secret, SecureRandom.hex(32)
  set :erb, escape_html: true
end

configure(:development) do
  require 'sinatra/reloader'
  also_reload 'database_persistence.rb'
end

before do
  @storage = DatabasePersistence.new
  session[:error] = [] unless session[:error]
end

after do
  @storage.disconnect
end

helpers do
  def statuses
    %w(CANCELLED COMPLETED OPEN)
  end
end

def check_login(last_path)
  return if session[:username]
  session[:last_request] = last_path
  redirect '/login'
end

def check_empty_fields(params)
  return unless params.any? { |_, input| input.strip.empty? }
  session[:error] << 'Fields cannot be empty.'
end

def check_haz_certified(hazardous, trucker_id)
  error = <<~TEXT
             Cannot assign this trucker to a hazardous shipment.
             They are not certified.
          TEXT
  return unless hazardous == 't' && !@storage.trucker_haz_certified?(trucker_id)
  session[:error] << error
end

def check_char_size(*input)
  return unless input.any? { |entry| entry.strip.size > 50 }
  session[:error] << 'Fields must be a maximum of 50 characters.'
end

def check_valid_haz_status(haz)
  return if %w(t f true false yes no y n).include?(haz)
  error = 'Hazardous status must be Y or N. Please select from dropdown.'
  session[:error] << error
end

def check_valid_trucker_id(trucker_id)
  return if @storage.all_truckers.field_values('id').include?(trucker_id)
  error = <<~TEXT
            That is not a valid trucking company.
            Please select one from the dropdown menu.
          TEXT
  session[:error] << error
end

def format_location(city)
  city.strip.split.map(&:capitalize).join(' ')
end

def edit_shipment_arr(params)
  [params[:del_date],
   format_location(params[:origin_city]),
   params[:origin_state].strip.upcase,
   format_location(params[:dest_city]),
   params[:dest_state].strip.upcase,
   params[:hazardous],
   params[:status],
   params[:trucker_id],
   params[:id]]
end

def add_shipment_arr(params)
  [params[:del_date],
   format_location(params[:origin_city]),
   params[:origin_state].strip.upcase,
   format_location(params[:dest_city]),
   params[:dest_state].strip.upcase,
   params[:hazardous],
   params[:status],
   params[:trucker_id]]
end

def check_date_format(query)
  if query.match(%r{\d{2}/\d{2}/\d{2}}) || query.match(/\d{2}\-\d{2}\-\d{2}/)
    query
  else
    session[:error] << 'Use MM/DD/YY format to search dates.'
    nil
  end
end

def check_state_format(*states)
  return states[0] unless states.any? do |state|
    state.strip.size != 2 || state.strip.match(/[^a-zA-Z]/)
  end
  session[:error] << 'State must be in correct 2-letter format.'
  nil
end

def check_haz_format(query)
  return query if %w(y n yes no).include?(query)
  session[:error] << 'Type Y or N for search hazardous vs non-hazardous shipments.'
  nil
end

def check_trucker_id_format(query)
  @storage.find_trucker_id(query) ? @storage.find_trucker_id(query)[0] : nil
end

def check_status_format(query)
  return query if %w(cancelled completed open).include?(query)
  session[:error] << 'Please search a valid status (OPEN, COMPLETED, or CANCELLED).'
  nil
end

def find_query(query_by, query)
  if query_by == 'del_date'
    check_date_format(query)
  elsif query_by == 'origin_state' || query_by == 'dest_state'
    check_state_format(query)
  elsif query_by == 'hazardous'
    check_haz_format(query)
  elsif query_by == 'status'
    check_status_format(query)
  elsif query_by == 'trucker_id'
    check_trucker_id_format(query)
  else
    query
  end
end

def valid_offset?(offset, results_qty)
  return true if offset == 0
  offset < results_qty && offset >= 0
end

def check_empty_search_fields(query)
  return unless query.empty?
  session[:error] << 'Search field cannot be empty.'
end

def check_valid_query_by(query_by)
  return if @storage.valid_search_parameters.include?(query_by)
  error = 'Invalid search parameter! Please select one from the dropdown.'
  session[:error] << error
end

def check_trucker_exists(name, id=nil)
  if id
    other_truckers = @storage.trucker_names.map(&:downcase)
    other_truckers.delete(@storage.trucker_name(id).downcase)
    return unless other_truckers.include?(name.strip.downcase)
  else
    return unless @storage.trucker_exist?(name.strip)
  end
  session[:error] << 'This trucking company already exists.'
end

def find_results(query_by, query, offset)
  case query_by
  when 'del_date'
    @storage.search_shipments_by_del_date(query, offset)
  when 'origin_city'
    @storage.search_shipments_by_origin_city(query, offset)
  when 'origin_state'
    @storage.search_shipments_by_origin_state(query, offset)
  when 'dest_city'
    @storage.search_shipments_by_dest_city(query, offset)
  when 'dest_state'
    @storage.search_shipments_by_dest_state(query, offset)
  when 'hazardous'
    @storage.search_shipments_by_hazardous(query, offset)
  when 'status'
    @storage.search_shipments_by_status(query, offset)
  when 'trucker_id'
    @storage.search_shipments_by_trucker_id(query, offset)
  end
end

def find_results_qty(query_by, query)
  case query_by
  when 'del_date' then @storage.results_qty_by_del_date(query)
  when 'origin_city' then @storage.results_qty_by_origin_city(query)
  when 'origin_state' then @storage.results_qty_by_origin_state(query)
  when 'dest_city' then @storage.results_qty_by_dest_city(query)
  when 'dest_state' then @storage.results_qty_by_dest_state(query)
  when 'hazardous' then @storage.results_qty_by_hazardous(query)
  when 'status' then @storage.results_qty_by_status(query)
  when 'trucker_id' then @storage.results_qty_by_trucker_id(query)
  end
end

# Redirects to all shipments or login
get '/' do
  check_login('/shipments/page/0')
  redirect '/shipments/page/0'
end

# Display login
get '/login' do
  erb :login
end

# Login
post '/login' do
  if @storage.user_exists?(params[:username])
    password = @storage.password(params[:username])

    if BCrypt::Password.new(password) == params[:password]
      session[:username] = params[:username]
      session[:success] = 'Welcome!'
      redirect session[:last_request] || '/shipments/page/0'
    end

    session[:error] << 'Invalid credentials. Please try again.'
    erb :login
  end

  session[:error] << 'Invalid credentials. Please try again.'
  erb :login
end

# Display all shipments
get '/shipments/page/:page_num' do
  check_login("/shipments/page/#{params[:page_num]}")
  redirect not_found if params[:page_num] =~ /\D/ # checks for non digits

  @offset = params[:page_num].to_i * 5
  @shipments_qty = @storage.shipments_qty

  if valid_offset?(@offset, @shipments_qty)
    @shipments = @storage.all_shipments(@offset)
    erb :shipments
  else
    redirect not_found
  end
end

# Display edit shipment form
get '/shipments/:id/edit' do
  check_login("/shipments/#{params[:id]}/edit")
  redirect not_found if params[:id] =~ /\D/
  @shipment = @storage.find_shipment(params[:id])

  if @shipment.values[0]
    @trucker = @storage.trucker_name(@shipment.field_values('trucker_id')[0])
    @truckers = @storage.all_truckers
    erb :edit_shipment
  else
    redirect not_found
  end
end

# Edit shipment
post '/shipments/:id/edit' do
  check_login("/shipments/#{params[:id]}/edit")

  invalid_haz = check_valid_haz_status(params[:hazardous].downcase)
  invalid_trucker = check_valid_trucker_id(params[:trucker_id])
  check_empty_fields(params)
  check_state_format(params[:origin_state], params[:dest_state])
  check_char_size(params[:origin_city], params[:dest_city])

  unless invalid_haz || invalid_trucker
    check_haz_certified(params[:hazardous], params[:trucker_id])
  end

  if session[:error].empty?
    edit_args = edit_shipment_arr(params)
    @storage.update_shipment(edit_args)
    session[:success] = 'Shipment has been updated!'
    redirect '/shipments/page/0'
  end

  @shipment = @storage.find_shipment(params[:id])
  @truckers = @storage.all_truckers
  erb :edit_shipment
end

# Delete shipment
post '/shipments/:id/delete' do
  check_login('/shipments/page/0')
  @storage.delete_shipment(params[:id])
  redirect '/shipments/page/0'
end

# Display add new shipment form
get '/shipments/new' do
  check_login('/shipments/new')

  if @storage.all_truckers.ntuples == 0
    error = <<~TEXT
              There are no trucking companies currently in system.
              At least one must be added before a shipment can be entered.
            TEXT
    session[:error] << error
    redirect '/shipments/page/0'
  end

  @truckers = @storage.all_truckers
  erb :new_shipment
end

# Add new shipment
post '/shipments/new' do
  check_login('/shipments/new')

  invalid_haz = check_valid_haz_status(params[:hazardous].downcase)
  invalid_trucker = check_valid_trucker_id(params[:trucker_id])
  check_empty_fields(params)
  check_state_format(params[:origin_state], params[:dest_state])
  check_char_size(params[:origin_city], params[:dest_city])

  unless invalid_haz || invalid_trucker
    check_haz_certified(params[:hazardous], params[:trucker_id])
  end

  if session[:error].empty?
    add_args = add_shipment_arr(params)
    @storage.add_shipment(add_args)
    session[:success] = 'Shipment added!'
    redirect '/shipments/page/0'
  else
    @shipment = @storage.find_shipment(params[:id])
    @truckers = @storage.all_truckers
    erb :new_shipment
  end
end

# Search shipments
get '/shipments/results/page/:page_num' do
  path = "/shipments/results/page/#{params[:page_num]}?" \
         "query_by=#{params[:query_by]}&" \
         "query=#{find_query(params[:query_by], params[:query])}"
  check_login(path)

  redirect not_found if params[:page_num] =~ /\D/

  @offset = params[:page_num].to_i * 5
  check_empty_search_fields(params[:query])
  check_valid_query_by(params[:query_by])
  query = find_query(params[:query_by], params[:query].strip.downcase)

  if session[:error].empty?
    @results = nil
    return erb :results if query.nil?

    @results = find_results(params[:query_by], query, @offset)
    @results_qty = find_results_qty(params[:query_by], query)
    redirect not_found if @results.nil? || @results_qty.nil?

    return erb :results if valid_offset?(@offset, @results_qty)

    redirect not_found
  end

  @results_qty = 0
  redirect '/shipments/page/0' if valid_offset?(@offset, @results_qty)

  redirect not_found
end

# Display all truckers
get '/truckers/page/:page_num' do
  check_login("/truckers/page/#{params[:page_num]}")
  redirect not_found if params[:page_num] =~ /\D/

  @offset = params[:page_num].to_i * 5
  @truckers_qty = @storage.truckers_qty

  if valid_offset?(@offset, @truckers_qty)
    @truckers = @storage.display_truckers(@offset)
    erb :truckers
  else
    redirect not_found
  end
end

# Display add new trucker form
get '/truckers/new' do
  check_login('/truckers/new')
  erb :new_trucker
end

# Add new trucker
post '/truckers/new' do
  check_login('/truckers/new')
  check_valid_haz_status(params[:haz_certified].downcase)
  check_empty_fields(params)
  check_state_format(params[:state])
  check_trucker_exists(params[:name])
  check_char_size(params[:name], params[:street], params[:city])

  if session[:error].empty?
    @name = params[:name].strip
    @haz_certified = params[:haz_certified]
    @street = format_location(params[:street])
    @city = format_location(params[:city])
    @state = params[:state].strip.upcase
    @storage.add_trucker(@name, @haz_certified, @street, @city, @state)
    session[:success] = 'Trucking company added!'
    redirect '/truckers/page/0'
  else
    erb :new_trucker
  end
end

# Display trucker details
get '/truckers/:id' do
  check_login("/truckers/#{params[:id]}")
  redirect not_found if params[:id] =~ /\D/

  if @storage.find_trucker(params[:id]).values[0]
    @trucker_name = @storage.trucker_name(params[:id])
    @haz_certified = @storage.trucker_haz_certified?(params[:id])
    @street = @storage.find_address(params[:id]).field_values('street')[0]
    @city_state = @storage.trucker_location(params[:id])
    erb :trucker_details
  else
    redirect not_found
  end
end

# Display edit trucker form
get '/truckers/:id/edit' do
  check_login("/truckers/#{params[:id]}/edit")
  redirect not_found if params[:id] =~ /\D/

  if @storage.find_trucker(params[:id]).values[0]
    @trucker = @storage.find_trucker(params[:id])
    @address = @storage.find_address(params[:id])
    erb :edit_trucker
  else
    redirect not_found
  end
end

# Edit trucker info
post '/truckers/:id/edit' do
  check_login("/truckers/#{params[:id]}/edit")
  check_valid_haz_status(params[:haz_certified].downcase)
  check_empty_fields(params)
  check_state_format(params[:state])
  check_trucker_exists(params[:name], params[:id])
  check_char_size(params[:name], params[:street], params[:city])

  if session[:error].empty?
    @name = params[:name].strip
    @haz_certified = params[:haz_certified]
    @id = params[:id]
    @street = params[:street].strip.split.map(&:capitalize).join(' ')
    @city = params[:city].strip.split.map(&:capitalize).join(' ')
    @state = params[:state].strip.upcase
    @storage.update_trucker(@name, @haz_certified, @id)
    @storage.update_address(@street, @city, @state, @id)
    session[:success] = 'Trucking company has been updated!'
    redirect "/truckers/#{params[:id]}"
  else
    erb :edit_trucker
  end
end

# Delete trucker
post '/truckers/:id/delete' do
  check_login("/truckers/#{params[:id]}")
  @storage.delete_trucker(params[:id])
  redirect '/truckers/page/0'
end

# Logout
post '/logout' do
  session.delete(:last_request)
  session.delete(:username)
  redirect '/login'
end

not_found do
  erb :not_found
end
