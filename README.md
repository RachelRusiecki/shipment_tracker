This project is a simple shipment tracker that tracks trucking shipments and the trucking company used for each respective move. It lets the user create, update, and delete multiple shipments and trucking companies. The project is a Sinatra application that uses Ruby, PostgreSQL, and the Ruby PG gem. There are 3 main database tables along with an additional table for usernames and passwords. The 'truckers' table stores data for all trucking companies. The 'shipments' table stores data for all shipments and has a foreign key that points to a trucking company's primary key, creating a one-to-many relationship. The 'addresses' table tracks all addresses for the trucking companies and has a foreign key that points to a trucking company's primary key as well.

This project uses the following Ruby version and Ruby gems (also listed in the Gemfile):

Ruby version 3.2.5

Gem bcrypt version 3.1.2
Gem pg version 1.5
Gem sinatra version 4.0
Gem sinatra-contrib version 4.0
Gem tilt version 2.4
Gem webrick version 1.8
Gem erubis
Gem rackup

The browser used to develop this project was Google Chrome version 129.0.6668.90 (Official Build) (64-bit). The PostgreSQL version used to develop this project was 14.13 (Ubuntu 14.13-0ubuntu0.22.04.1).

Follow the below steps to run this project.

1. Ensure Ruby, Bundler, and PostgreSQL are installed on your computer. The Ruby and PostgreSQL version are listed above.
2. Run `bundle install` from the project root directory in the command line to ensure all necessary gems and their dependencies are downloaded.
3. Create a database on your local machine called `shipment_tracker`.
4. Move to the project root directory in the command line and import the `schema.sql` file to the newly created database by running `psql -d shipment_tracker < schema.sql`.
5. Run `ruby shipment_tracker.rb` in the command line to start the application.
6. In the web browser address bar, type in 'localhost' and the port number specified in the command line message, for example 'localhost:4567'.
7. To log in, enter the username 'admin' and the password 'password123'.

There is a main Ruby file `shipment_tracker.rb` that defines all the various routes of the application. There is also a `database_persistence.rb` file and `DatabasePersistence` class that handles the interaction with the database. There are CRUD capabilities for both the shipments and truckers tables. Since both the shipments' and addresses' foreign key point to a trucking company's primary key, deleting a trucking company automatically deletes any related shipments and addresses. This also means there must be data in the truckers table before any shipments can be entered. There is error handling to check for this in the application. There are also formatting checks in place to ensure the integrity of the tables and their data.

Each shipment has an expected delivery date, origin city and state, destination city and state, a status, and an assigned trucking company, and shows whether or not the shipment is hazardous. The shipments displayed are sorted by the delivery date in a descending order. This is to ensure the newer shipments are shown first. They are then sorted by the origin state to make sure the shipments stay in the same order with each new HTTP request.

There is also the option to search shipments by any of the above parameters. The user must search in a specific format if searching by the delivery date, origin or destination state, or hazardous parameters, though the delivery date can handle both MM/DD/YY and MM-DD-YY formats. This was a design choice to ensure the SQL queries to the database worked correctly as well as to give the user some guidance on what to search for.

Each trucking company has a name and address and shows whether they are certified to move hazardous shipments. There is error handling built into the code so that companies that are not hazardous certified cannot be assigned to hazardous shipments. The trucking companies are displayed alphabetically and their location is also displayed. This was a design choice because in the real world, a user would probably look for a trucking company near where their shipment is coming from or going to.

When displaying shipments or trucking companies, results are limited to 5 items per page. This was acheived by adding a 'LIMIT' and 'OFFSET' to some of the database persistence queries.

As far as security goes, all user input and SQL queries are sanitized and users must log in for all operations.

There were some tradeoffs I had to make when designing and implementing this project. For example, while there are are some limits to what the user can input, some fields allow input that might not make complete sense in the real world. The state fields take 2 letters, though they can be any 2 alphabetical letters. This allows the user to input an invalid US abbreviation, but it also expands the shipments to cities/states outside of the United States. Also, when searching shipments by the assigned trucking company, the user must input the exact trucking company name. It will not search for partial names. I made the choice to do this so that all searches query the database using the same `DatabasePersistence` method. It also ensures the user only sees results for the trucking company they intended to search for. If the project were to grow and hold many more trucking companies, it would be important to only show results for one company and not multiple that might have similar names. Another example of something that might not make complate sense in the real world is that shipments are automatically deleted if the assigned trucker is deleted. This is for the sake of maintaining the cascading delete between the foreign and primary keys of the 2 tables. These are just a few of examples of some of the design choices and tradeoffs I encountered.

This project has plenty of room for expansion, but is a good starting point for tracking shipments between 2 locations. Its purpose is to provide simple information on the most important aspects of a given shipment.
