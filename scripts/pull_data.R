library(DBI)
library(dplyr)
library(airGradR)

source(here::here('functions','utils.R'))

if(!dir.exists(here::here('data'))){
  dir.create(here::here('data'))
}

con = connect_to_db(FALSE)

tables = dbListTables(con)

locations = infer_locations_in_place(keyring::key_get("airgradient"))

for(i in 1:length(locations)){
  
  fromDate = NULL
  
  tenDaysAgo = (Sys.time()-lubridate::duration(10, "days")) |> 
    lubridate::with_tz("UTC")
  
  if(!dbExistsTable(con, "raw")){
    fromDate = tenDaysAgo
  }else{
    fromDate = dplyr::tbl(con, "raw") |> 
      dplyr::filter(locationId == !!as.integer(locations[i])) |> 
      dplyr::filter(timestamp == max(timestamp, na.rm = T)) |> 
      dplyr::pull(timestamp) 
    
    # there *shouldn't* be duplicates, but protect against them here
    fromDate = fromDate[1]
    
    if(length(fromDate) == 0 | is.na(fromDate) | fromDate < tenDaysAgo){
      fromDate = tenDaysAgo
    }
    
  }
  
  dat = ag_req_location_measures_raw(
    locationId = locations[i], 
    token = keyring::key_get("airgradient"), 
    from = fromDate,
    to = lubridate::with_tz(Sys.time(), "UTC")
  ) |> 
    dplyr::filter(
      timestamp > fromDate
    )
  
  if(nrow(dat) > 0){
    dbWriteTable(
      conn = con, 
      name = "raw",
      value = dat,
      append = TRUE
    ) 
    
    message(glue::glue("[{Sys.time()}] Wrote {nrow(dat)} rows to location {locations[i]}"))
  }else{
    message(glue::glue("[{Sys.time()}] Zero new rows avalible for location {locations[i]}"))
  }
  
}

dbDisconnect(con, shutdown = T)
