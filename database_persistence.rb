require 'pg'

class DatabasePersistence
  def initialize
    @db = PG.connect(dbname: 'shipment_tracker')
  end

  def disconnect
    @db.close
  end

  def user_exists?(username)
    sql = 'SELECT id FROM users WHERE username = $1'
    @db.exec_params(sql, [username]).ntuples > 0
  end

  def password(username)
    sql = 'SELECT password FROM users WHERE username = $1'
    @db.exec_params(sql, [username]).values[0][0]
  end

  def all_shipments(offset)
    sql = <<~SQL
            SELECT shipments.id, del_date, origin_city, origin_state, dest_city, dest_state, hazardous, status, trucker_id, name
              FROM shipments
              JOIN truckers
              ON shipments.trucker_id = truckers.id
              ORDER BY del_date DESC, origin_state
              LIMIT 5 OFFSET $1
          SQL
    @db.exec_params(sql, [offset])
  end

  def valid_search_parameters
    sql = <<~SQL
            SELECT del_date, origin_city, origin_state, dest_city, dest_state, hazardous, status, trucker_id
              FROM shipments
          SQL
    @db.exec_params(sql).fields
  end

  def trucker_name(id)
    sql = 'SELECT name FROM truckers WHERE id = $1'
    @db.exec_params(sql, [id]).values[0][0]
  end

  def find_shipment(id)
    sql = 'SELECT * FROM shipments WHERE id = $1'
    @db.exec_params(sql, [id])
  end

  def all_truckers
    sql = 'SELECT * FROM truckers ORDER BY name'
    @db.exec_params(sql)
  end

  def display_truckers(offset)
    sql = 'SELECT * FROM truckers ORDER BY UPPER(name) LIMIT 5 OFFSET $1'
    @db.exec_params(sql, [offset])
  end

  def trucker_location(trucker_id)
    sql = <<~SQL
            SELECT addresses.city, addresses.state
              FROM addresses
              JOIN truckers
              ON addresses.trucker_id = truckers.id
              WHERE truckers.id = $1
          SQL
    @db.exec_params(sql, [trucker_id]).values[0].join(', ')
  end

  def trucker_haz_certified?(trucker_id)
    sql = 'SELECT haz_certified FROM truckers WHERE id = $1'
    @db.exec_params(sql, [trucker_id]).values[0][0] == 't'
  end

  def update_shipment(argument_arr)
    sql = <<~SQL
            UPDATE shipments
              SET (del_date, origin_city, origin_state, dest_city, dest_state, hazardous, status, trucker_id) = ($1, $2, $3, $4, $5, $6, $7, $8)
              WHERE id = $9
          SQL
    @db.exec_params(sql, argument_arr)
  end

  def delete_shipment(id)
    sql = 'DELETE FROM shipments WHERE id = $1'
    @db.exec_params(sql, [id])
  end

  def add_shipment(argument_arr)
    sql = <<~SQL
            INSERT INTO shipments (del_date, origin_city, origin_state, dest_city, dest_state, hazardous, status, trucker_id)
              VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
          SQL
    @db.exec_params(sql, argument_arr)
  end

  def search_shipments_by_del_date(query, offset)
    sql = <<~SQL
            SELECT * FROM shipments
              WHERE del_date = $1
              ORDER by del_date DESC, origin_state
              LIMIT 5 OFFSET $2
          SQL
    @db.exec_params(sql, [query, offset])
  end

  def results_qty_by_del_date(query)
    sql = <<~SQL
            SELECT COUNT(id)
              FROM shipments
              WHERE del_date = $1
          SQL
    @db.exec_params(sql, [query]).values[0][0].to_i
  end

  def search_shipments_by_origin_city(query, offset)
    sql = <<~SQL
            SELECT * FROM shipments
              WHERE UPPER(origin_city) = UPPER($1)
              ORDER by del_date DESC, origin_state
              LIMIT 5 OFFSET $2
          SQL
    @db.exec_params(sql, [query, offset])
  end

  def results_qty_by_origin_city(query)
    sql = <<~SQL
            SELECT COUNT(id)
              FROM shipments
              WHERE UPPER(origin_city) = UPPER($1)
          SQL
    @db.exec_params(sql, [query]).values[0][0].to_i
  end

  def search_shipments_by_origin_state(query, offset)
    sql = <<~SQL
            SELECT * FROM shipments
              WHERE UPPER(origin_state) = UPPER($1)
              ORDER by del_date DESC, origin_state
              LIMIT 5 OFFSET $2
          SQL
    @db.exec_params(sql, [query, offset])
  end

  def results_qty_by_origin_state(query)
    sql = <<~SQL
            SELECT COUNT(id)
              FROM shipments
              WHERE UPPER(origin_state) = UPPER($1)
          SQL
    @db.exec_params(sql, [query]).values[0][0].to_i
  end

  def search_shipments_by_dest_city(query, offset)
    sql = <<~SQL
            SELECT * FROM shipments
              WHERE UPPER(dest_city) = UPPER($1)
              ORDER by del_date DESC, origin_state
              LIMIT 5 OFFSET $2
          SQL
    @db.exec_params(sql, [query, offset])
  end

  def results_qty_by_dest_city(query)
    sql = <<~SQL
            SELECT COUNT(id)
              FROM shipments
              WHERE UPPER(dest_city) = UPPER($1)
          SQL
    @db.exec_params(sql, [query]).values[0][0].to_i
  end

  def search_shipments_by_dest_state(query, offset)
    sql = <<~SQL
            SELECT * FROM shipments
              WHERE UPPER(dest_state) = UPPER($1)
              ORDER by del_date DESC, origin_state
              LIMIT 5 OFFSET $2
          SQL
    @db.exec_params(sql, [query, offset])
  end

  def results_qty_by_dest_state(query)
    sql = <<~SQL
            SELECT COUNT(id)
              FROM shipments
              WHERE UPPER(dest_state) = UPPER($1)
          SQL
    @db.exec_params(sql, [query]).values[0][0].to_i
  end

  def search_shipments_by_hazardous(query, offset)
    sql = <<~SQL
            SELECT * FROM shipments
              WHERE hazardous = $1
              ORDER by del_date DESC, origin_state
              LIMIT 5 OFFSET $2
          SQL
    @db.exec_params(sql, [query, offset])
  end

  def results_qty_by_hazardous(query)
    sql = <<~SQL
            SELECT COUNT(id)
              FROM shipments
              WHERE hazardous = $1
          SQL
    @db.exec_params(sql, [query]).values[0][0].to_i
  end

  def search_shipments_by_status(query, offset)
    sql = <<~SQL
            SELECT * FROM shipments
              WHERE UPPER(status) = UPPER($1)
              ORDER by del_date DESC, origin_state
              LIMIT 5 OFFSET $2
          SQL
    @db.exec_params(sql, [query, offset])
  end

  def results_qty_by_status(query)
    sql = <<~SQL
            SELECT COUNT(id)
              FROM shipments
              WHERE UPPER(status) = UPPER($1)
          SQL
    @db.exec_params(sql, [query]).values[0][0].to_i
  end

  def search_shipments_by_trucker_id(query, offset)
    sql = <<~SQL
            SELECT * FROM shipments
              WHERE trucker_id = $1
              ORDER by del_date DESC, origin_state
              LIMIT 5 OFFSET $2
          SQL
    @db.exec_params(sql, [query, offset])
  end

  def results_qty_by_trucker_id(query)
    sql = <<~SQL
            SELECT COUNT(id)
              FROM shipments
              WHERE trucker_id = $1
          SQL
    @db.exec_params(sql, [query]).values[0][0].to_i
  end

  def find_trucker(id)
    sql = 'SELECT * FROM truckers WHERE id = $1'
    @db.exec_params(sql, [id])
  end

  def find_trucker_id(trucker_name)
    sql = 'SELECT id from truckers WHERE UPPER(name) = UPPER($1)'
    @db.exec_params(sql, [trucker_name]).values[0]
  end

  def trucker_exist?(name)
    sql = 'SELECT id FROM truckers WHERE UPPER(name) = UPPER($1)'
    @db.exec_params(sql, [name]).ntuples > 0
  end

  def add_trucker(name, haz_certified, street, city, state)
    sql = <<~SQL
      INSERT INTO truckers (name, haz_certified)
        VALUES ($1, $2)
    SQL
    @db.exec_params(sql, [name, haz_certified])

    sql = <<~SQL
      INSERT INTO addresses (street, city, state, trucker_id)
        VALUES ($1, $2, $3, (SELECT id FROM truckers WHERE name = $4))
    SQL
    @db.exec_params(sql, [street, city, state, name])
  end

  def find_address(trucker_id)
    sql = 'SELECT * from addresses WHERE trucker_id = $1'
    @db.exec_params(sql, [trucker_id])
  end

  def trucker_names
    sql = 'SELECT name FROM truckers'
    @db.exec_params(sql).values.flatten
  end

  def update_trucker(name, haz_certified, id)
    sql = <<~SQL
      UPDATE truckers
        SET (name, haz_certified) = ($1, $2)
        WHERE id = $3
    SQL
    @db.exec_params(sql, [name, haz_certified, id])
  end

  def update_address(street, city, state, id)
    sql = <<~SQL
      UPDATE addresses
        SET (street, city, state) = ($1, $2, $3)
        WHERE trucker_id = $4
    SQL
    @db.exec_params(sql, [street, city, state, id])
  end

  def delete_trucker(id)
    sql = 'DELETE FROM truckers WHERE id = $1'
    @db.exec_params(sql, [id])
  end

  def shipments_qty
    sql = 'SELECT COUNT(id) FROM shipments'
    @db.exec_params(sql).values[0][0].to_i
  end

  def truckers_qty
    sql = 'SELECT COUNT(id) FROM truckers'
    @db.exec_params(sql).values[0][0].to_i
  end
end
