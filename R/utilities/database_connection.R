# Install required dependencies
if(!requireNamespace("DBI", quietly = TRUE)) {
  print("Downloading required package 'DBI'")
  install.packages("DBI")
}

if(!requireNamespace("RPostgres", quietly = TRUE)) {
  print("Downloading required package 'RPostgres'")
  install.packages("RPostgres")
}

# Load required packages
library(DBI)
library(RPostgres)

# Establish a standardized database connection function
connect_database <- function() {
  con <- DBI::dbConnect(
    RPostgres::Postgres(),
    host = Sys.getenv("PGHOST"),
    port = as.integer(Sys.getenv("PGPORT")),
    dbname = Sys.getenv("PGDATABASE"),
    user = Sys.getenv("PGUSER"),
    password = Sys.getenv("PGPASSWORD")
  )
  
  message("Successful Connection to ", DBI::dbGetInfo(con)$dbname)
  
  return(con)
}