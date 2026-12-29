db_path = function(){
  here::here('data','wacl-indoor-sensors.duckdb')
}

connect_to_db = function(read_only = TRUE){
  
  con = DBI::dbConnect(
    drv = duckdb::duckdb(),
    dbdir = db_path(),
    read_only = read_only
  )
  
  con
  
}