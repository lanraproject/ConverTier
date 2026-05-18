run_app <- function() {
  appDir <- system.file("app", package = "ConverTier")
  
  if (appDir == "") {
    stop("Aplikasi tidak ditemukan")
  }
  
  shiny::runApp(appDir)
}
