library(shiny)
library(dplyr)
library(plotly)
library(ggplot2)

source(here::here(here::here('functions','utils.R')))

ui <- fluidPage(

    # Application title
    titlePanel("WACL Indoor Air Quality Sensors"),

    # Sidebar 
    sidebarLayout(
      sidebarPanel(
        dateRangeInput(
          inputId = "dateRange",
          label = "Date Range",
          start = lubridate::with_tz(Sys.time(), "UTC")-lubridate::duration(7, "days"),
          end = lubridate::with_tz(Sys.time(), "UTC")
        ),
        selectInput(
          inputId = "variable",
          label = "Select Variable",
          choices = c("pm01", "pm02", "pm10", "pm01_corrected", "pm02_corrected", "pm10_corrected",
                      "pm003Count", "atmp", "rhum", "rco2", "atmp_corrected", "rhum_corrected", 
                      "rco2_corrected", "tvoc"),
          selected = "rco2"
          )
      ),
      
      mainPanel(
        plotlyOutput("plot")
      )
    )
)

server <- function(input, output) {
  
  con = connect_to_db()
  
  output$plot = renderPlotly({
    tbl(con, "raw") |> 
      collect() |> 
      filter(between(timestamp, min(input$dateRange), max(input$dateRange))) |> 
      plot_ly(x = ~timestamp, y = ~get(input$variable), type = "scatter", mode = "lines", split = ~locationName)
  })
  
}

# Run the application 
shinyApp(ui = ui, server = server)
