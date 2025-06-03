# Load necessary R libraries
library(shiny)
library(ggplot2)
library(plotly) # For interactive plots
library(shinydashboard) # For a dashboard layout
library(shinyWidgets) # For more advanced UI elements like prettySwitch
library(tidyr) # For data manipulation, specifically pivot_longer

# Define the User Interface (UI) for the Shiny app
ui <- dashboardPage(
  # Dashboard Header: Title of the application
  dashboardHeader(title = "HCM Patient Simulator"),
  
  # Dashboard Sidebar: Navigation menu for different sections of the app
  dashboardSidebar(
    sidebarMenu(
      menuItem("Patient Profile", tabName = "profile", icon = icon("user")),
      menuItem("LVOT Dynamics", tabName = "lvot", icon = icon("heartbeat")),
      menuItem("Symptom Management", tabName = "symptoms", icon = icon("thermometer-half")),
      menuItem("Risk Assessment", tabName = "risk", icon = icon("exclamation-triangle"))
    )
  ),
  
  # Dashboard Body: Contains the main content of the application
  dashboardBody(
    # Custom CSS for enhanced aesthetics and responsiveness
    tags$head(
      tags$style(HTML("
        /* General background color for the content area */
        .content-wrapper, .right-side {
          background-color: #f0f2f5; /* Light grey background */
        }
        /* Styling for information boxes */
        .box {
          border-radius: 15px; /* Rounded corners */
          box-shadow: 0 4px 8px rgba(0,0,0,0.1); /* Subtle shadow for depth */
        }
        /* Styling for small value boxes */
        .small-box {
          border-radius: 15px;
          box-shadow: 0 4px 8px rgba(0,0,0,0.1);
        }
        /* Customizing slider input (irs = ion.rangeSlider) */
        .irs-bar, .irs-bar-edge, .irs-single, .irs-from, .irs-to {
          background: #007bff; /* Blue color for slider bar */
          border-color: #007bff;
        }
        .irs-handle {
          border: 1px solid #007bff; /* Blue border for slider handle */
        }
        /* Styling for primary action buttons */
        .btn-primary {
          background-color: #007bff; /* Blue background */
          border-color: #007bff;
          margin-bottom: 8px; /* Spacing between buttons */
          width: 100%; /* Full width for better touch targets */
          border-radius: 8px; /* Rounded corners */
        }
        .btn-primary:hover {
          background-color: #0056b3; /* Darker blue on hover */
          border-color: #0056b3;
        }
        /* Styling for danger/reset button */
        .btn-danger {
          background-color: #dc3545; /* Red background */
          border-color: #dc3545;
          margin-top: 15px; /* Spacing above reset button */
          width: 100%;
          border-radius: 8px;
        }
        .btn-danger:hover {
          background-color: #c82333;
          border-color = #bd2130;
        }
        /* Styling for headings */
        h2, h3, h4 {
          color: #333; /* Dark grey text color */
        }
        /* Spacing for Shiny input containers */
        .shiny-input-container {
          margin-bottom: 20px;
        }
        /* Ensure responsive layout for small screens */
        @media (max-width: 767px) {
          .box, .small-box {
            margin-bottom: 15px;
          }
          .btn-primary, .btn-danger {
            font-size: 0.9em;
            padding: 8px 12px;
          }
          .main-sidebar {
            width: 100%; /* Full width sidebar on small screens */
          }
          .main-sidebar .sidebar-menu li a {
            padding: 10px 15px; /* Adjust padding for menu items */
          }
          .content-wrapper {
            padding: 15px; /* Add padding to content wrapper */
          }
        }
      "))
    ),
    
    # Tab Items: Content for each menu item in the sidebar
    tabItems(
      # Patient Profile Tab
      tabItem(tabName = "profile",
              fluidRow(
                # New infoBox for introduction
                infoBox(
                  title = "Welcome, Medical Student!",
                  value = "Simulate HCM Patient Scenarios",
                  subtitle = "Adjust parameters, apply treatments, and observe outcomes.",
                  icon = icon("graduation-cap"),
                  color = "teal",
                  width = 12,
                  fill = TRUE
                )
              ),
              fluidRow(
                # Box for patient baseline parameters inputs
                box(title = "Patient Baseline Parameters", status = "primary", solidHeader = TRUE, width = 6,
                    # Slider for Left Ventricular (LV) wall thickness
                    sliderInput("lv_thickness", "LV Wall Thickness (mm)", min = 10, max = 30, value = 15, step = 1),
                    # Slider for baseline Left Ventricular Outflow Tract (LVOT) gradient
                    sliderInput("baseline_lvot", "Baseline LVOT Gradient (mmHg)", min = 0, max = 100, value = 20, step = 5),
                    # Slider for current stress/activity level
                    sliderInput("stress_level", "Current Stress/Activity Level", min = 0, max = 10, value = 3, step = 1),
                    # Switch to indicate if the patient is symptomatic
                    prettySwitch(inputId = "has_symptoms", label = "Patient is currently symptomatic", value = TRUE, status = "success", fill = TRUE)
                ),
                # Box for displaying patient status summaries using value boxes
                box(title = "Patient Status Summary", status = "info", solidHeader = TRUE, width = 6,
                    valueBoxOutput("lvot_status"), # Output for LVOT status
                    valueBoxOutput("symptom_status"), # Output for symptom status
                    valueBoxOutput("risk_status") # Output for SCD risk status
                )
              )
      ),
      
      # LVOT Dynamics Tab
      tabItem(tabName = "lvot",
              fluidRow(
                # Box for LVOT gradient simulation plot
                box(title = "LVOT Gradient Simulation", status = "primary", solidHeader = TRUE, width = 8,
                    plotlyOutput("lvot_gradient_plot", height = "400px") # Interactive plotly gauge
                ),
                # Box for interventions (treatments and stress simulation)
                box(title = "Interventions", status = "warning", solidHeader = TRUE, width = 4,
                    h4("Apply Treatment:"),
                    actionButton("apply_beta_blocker", "Beta-Blocker", icon = icon("pills"), class = "btn-primary"),
                    actionButton("apply_disopyramide", "Disopyramide", icon = icon("pills"), class = "btn-primary"),
                    actionButton("apply_myectomy", "Septal Myectomy", icon = icon("cut"), class = "btn-primary"),
                    hr(), # Horizontal rule for separation
                    h4("Simulate Stress:"),
                    actionButton("simulate_exercise", "Exercise", icon = icon("running"), class = "btn-primary"),
                    actionButton("simulate_rest", "Rest", icon = icon("bed"), class = "btn-primary"),
                    hr(),
                    actionButton("reset_simulation", "Reset Simulation", icon = icon("undo"), class = "btn-danger") # Reset button
                )
              ),
              fluidRow(
                # Box for abstract heart visualization
                box(title = "Abstract Heart Visualization", status = "info", solidHeader = TRUE, width = 12,
                    plotOutput("heart_visualization", height = "300px") # Static ggplot visualization
                )
              )
      ),
      
      # Symptom Management Tab
      tabItem(tabName = "symptoms",
              fluidRow(
                # Box for symptom severity plot over time
                box(title = "Symptom Severity Over Time", status = "primary", solidHeader = TRUE, width = 12,
                    plotlyOutput("symptom_plot", height = "400px") # Interactive plotly line plot
                )
              ),
              fluidRow(
                # Box for current symptom impact text summary
                box(title = "Symptom Impact", status = "info", solidHeader = TRUE, width = 12,
                    h4("Current Symptom Profile:"),
                    verbatimTextOutput("symptom_text") # Text output for symptom details
                )
              )
      ),
      
      # Risk Assessment Tab
      tabItem(tabName = "risk",
              fluidRow(
                # Box for selecting sudden cardiac death (SCD) risk factors
                box(title = "Sudden Cardiac Death (SCD) Risk Factors", status = "primary", solidHeader = TRUE, width = 6,
                    checkboxGroupInput("risk_factors", "Select known risk factors for SCD:",
                                       choices = c("Family history of SCD",
                                                   "Prior unexplained syncope",
                                                   "Non-sustained VT on Holter",
                                                   "Abnormal blood pressure response to exercise",
                                                   "Massive LV hypertrophy (>=30mm)"),
                                       selected = NULL) # No factors selected initially
                ),
                # Box for displaying calculated SCD risk
                box(title = "Calculated SCD Risk", status = "info", solidHeader = TRUE, width = 6,
                    h3("Estimated 5-year SCD Risk:"),
                    h2(textOutput("scd_risk_percentage")), # Text output for risk percentage
                    plotOutput("risk_gauge", height = "200px") # Gauge plot for risk
                )
              )
      )
    )
  )
)

# Define the Server logic for the Shiny app
server <- function(input, output, session) {
  
  # Reactive values to store and manage the simulation state dynamically
  sim_state <- reactiveValues(
    lv_thickness = 0,
    stress_level = 0,
    current_lvot_gradient = 0, # Added to sim_state for direct update
    symptom_data = data.frame(Time = numeric(), Dyspnea = numeric(), ChestPain = numeric(), Syncope = numeric()),
    treatments_applied = character(0),
    risk_factors_selected = character(0),
    has_symptoms = TRUE
  )
  
  # Observer to update sim_state's values and handle resets
  observeEvent(c(input$lv_thickness, input$baseline_lvot, input$stress_level, input$has_symptoms, input$reset_simulation), {
    is_reset_clicked <- input$reset_simulation > 0
    
    if (is_reset_clicked) {
      # Reset UI elements to their initial values
      updateSliderInput(session, "lv_thickness", value = 15)
      updateSliderInput(session, "baseline_lvot", value = 20)
      updateSliderInput(session, "stress_level", value = 3)
      updatePrettySwitch(session, "has_symptoms", value = TRUE)
      updateCheckboxGroupInput(session, "risk_factors", selected = NULL)
    }
    
    # Set initial reactive values based on current slider inputs
    sim_state$lv_thickness <- input$lv_thickness
    sim_state$stress_level <- input$stress_level
    sim_state$has_symptoms <- input$has_symptoms
    sim_state$treatments_applied <- character(0) # Clear treatments on reset/init
    sim_state$risk_factors_selected <- character(0) # Clear risk factors on reset/init
    
    # Calculate initial LVOT gradient
    base_gradient <- input$baseline_lvot
    stress_effect <- input$stress_level * 2
    sim_state$current_lvot_gradient <- max(0, base_gradient + stress_effect) # No treatments applied initially
    
    # Initialize symptom data for Time = 0 based on current state
    initial_dyspnea <- min(10, (sim_state$current_lvot_gradient / 10) + (input$stress_level * 0.5))
    initial_chest_pain <- min(10, (sim_state$current_lvot_gradient / 15) + (input$lv_thickness / 5))
    initial_syncope <- ifelse(sim_state$current_lvot_gradient > 50 && input$stress_level > 5,
                              min(10, (sim_state$current_lvot_gradient - 50) / 5 + (sim_state$stress_level - 5)),
                              0)
    
    if (!input$has_symptoms) {
      initial_dyspnea <- 0
      initial_chest_pain <- 0
      initial_syncope <- 0
    }
    
    sim_state$symptom_data <- data.frame(
      Time = 0,
      Dyspnea = initial_dyspnea,
      ChestPain = initial_chest_pain,
      Syncope = initial_syncope
    )
  }, ignoreInit = FALSE) # Ensure this runs on app start
  
  # Main observer to update LVOT gradient and append symptom data
  observe({
    # Ensure necessary reactive values are available before proceeding
    req(input$baseline_lvot, sim_state$stress_level, sim_state$lv_thickness, sim_state$has_symptoms, sim_state$treatments_applied)
    
    # Calculate new LVOT gradient based on current inputs and applied treatments
    base_gradient <- input$baseline_lvot
    stress_effect <- sim_state$stress_level * 2
    treatment_effect <- 0
    
    if ("Beta-Blocker" %in% sim_state$treatments_applied) {
      treatment_effect <- treatment_effect - 15
    }
    if ("Disopyramide" %in% sim_state$treatments_applied) {
      treatment_effect <- treatment_effect - 25
    }
    if ("Septal Myectomy" %in% sim_state$treatments_applied) {
      treatment_effect <- treatment_effect - 50
    }
    
    new_gradient <- max(0, base_gradient + stress_effect + treatment_effect)
    sim_state$current_lvot_gradient <- new_gradient # Update the reactive value
    
    # Calculate new symptom data point
    current_time_step <- max(sim_state$symptom_data$Time) + 1
    
    if (!sim_state$has_symptoms) {
      new_symptom_row <- data.frame(
        Time = current_time_step,
        Dyspnea = 0,
        ChestPain = 0,
        Syncope = 0
      )
    } else {
      dyspnea_severity <- min(10, (sim_state$current_lvot_gradient / 10) + (sim_state$stress_level * 0.5))
      chest_pain_severity <- min(10, (sim_state$current_lvot_gradient / 15) + (sim_state$lv_thickness / 5))
      syncope_severity <- ifelse(sim_state$current_lvot_gradient > 50 && sim_state$stress_level > 5,
                                 min(10, (sim_state$current_lvot_gradient - 50) / 5 + (sim_state$stress_level - 5)),
                                 0)
      
      new_symptom_row <- data.frame(
        Time = current_time_step,
        Dyspnea = dyspnea_severity,
        ChestPain = chest_pain_severity,
        Syncope = syncope_severity
      )
    }
    
    sim_state$symptom_data <- rbind(sim_state$symptom_data, new_symptom_row)
    if (nrow(sim_state$symptom_data) > 50) {
      sim_state$symptom_data <- tail(sim_state$symptom_data, 50)
    }
  })
  
  # Observer for applying specific treatments
  observeEvent(input$apply_beta_blocker, {
    if (!("Beta-Blocker" %in% sim_state$treatments_applied)) {
      sim_state$treatments_applied <- c(sim_state$treatments_applied, "Beta-Blocker")
    }
  })
  
  observeEvent(input$apply_disopyramide, {
    if (!("Disopyramide" %in% sim_state$treatments_applied)) {
      sim_state$treatments_applied <- c(sim_state$treatments_applied, "Disopyramide")
    }
  })
  
  observeEvent(input$apply_myectomy, {
    if (!("Septal Myectomy" %in% sim_state$treatments_applied)) {
      sim_state$treatments_applied <- c(sim_state$treatments_applied, "Septal Myectomy")
    }
  })
  
  # Observers for simulating stress/rest
  observeEvent(input$simulate_exercise, {
    updateSliderInput(session, "stress_level", value = min(10, input$stress_level + 3))
  })
  
  observeEvent(input$simulate_rest, {
    updateSliderInput(session, "stress_level", value = max(0, input$stress_level - 3))
  })
  
  # Observer to update the selected risk factors reactive value
  observeEvent(input$risk_factors, {
    sim_state$risk_factors_selected <- input$risk_factors
  })
  
  # Output: LVOT Status Value Box
  output$lvot_status <- renderValueBox({
    gradient <- sim_state$current_lvot_gradient # Use the directly updated reactive value
    if (gradient >= 50) {
      status_text <- "Severe Obstruction"
      status_color <- "red"
      status_icon <- icon("exclamation-circle")
    } else if (gradient >= 30) {
      status_text <- "Moderate Obstruction"
      status_color <- "yellow"
      status_icon <- icon("exclamation-triangle")
    } else {
      status_text <- "Mild/No Obstruction"
      status_color <- "green"
      status_icon <- icon("check-circle")
    }
    valueBox(
      paste0(round(gradient, 1), " mmHg"),
      status_text,
      icon = status_icon,
      color = status_color
    )
  })
  
  # Output: Symptom Status Value Box
  output$symptom_status <- renderValueBox({
    current_dyspnea <- min(10, (sim_state$current_lvot_gradient / 10) + (sim_state$stress_level * 0.5))
    current_chest_pain <- min(10, (sim_state$current_lvot_gradient / 15) + (sim_state$lv_thickness / 5))
    current_syncope <- ifelse(sim_state$current_lvot_gradient > 50 && sim_state$stress_level > 5,
                              min(10, (sim_state$current_lvot_gradient - 50) / 5 + (sim_state$stress_level - 5)),
                              0)
    if (!sim_state$has_symptoms) {
      current_dyspnea <- 0
      current_chest_pain <- 0
      current_syncope <- 0
    }
    
    total_severity <- current_dyspnea + current_chest_pain + current_syncope
    
    if (total_severity >= 15) {
      status_text <- "Highly Symptomatic"
      status_color <- "red"
      status_icon <- icon("head-side-mask")
    } else if (total_severity >= 5) {
      status_text <- "Moderately Symptomatic"
      status_color <- "yellow"
      status_icon <- icon("tired")
    } else {
      status_text <- "Minimally Symptomatic"
      status_color <- "green"
      status_icon <- icon("smile")
    }
    valueBox(
      paste0("Score: ", round(total_severity, 1)),
      status_text,
      icon = status_icon,
      color = status_color
    )
  })
  
  # Output: Risk Status Value Box
  output$risk_status <- renderValueBox({
    risk_score <- calculate_scd_risk(sim_state$risk_factors_selected, sim_state$current_lvot_gradient, sim_state$lv_thickness)
    if (risk_score >= 6) {
      status_text <- "High Risk"
      status_color <- "red"
      status_icon <- icon("skull-crossbones")
    } else if (risk_score >= 3) {
      status_text <- "Intermediate Risk"
      status_color <- "yellow"
      status_icon <- icon("exclamation")
    } else {
      status_text <- "Low Risk"
      status_color <- "green"
      status_icon <- icon("shield-alt")
    }
    valueBox(
      paste0(round(risk_score, 1), "%"),
      status_text,
      icon = status_icon,
      color = status_color
    )
  })
  
  
  # Plot: LVOT Gradient Gauge using Plotly
  output$lvot_gradient_plot <- renderPlotly({
    gradient_val <- sim_state$current_lvot_gradient # Use the directly updated reactive value
    
    plot_ly(
      type = "indicator",
      mode = "gauge+number",
      value = gradient_val,
      title = list(text = "LVOT Gradient (mmHg)", font = list(size = 24)),
      gauge = list(
        axis = list(range = c(0, 100), tickwidth = 1, tickcolor = "darkblue"),
        bar = list(color = "#007bff"),
        bgcolor = "white",
        borderwidth = 2,
        bordercolor = "gray",
        steps = list(
          list(range = c(0, 29), color = "#d4edda"),
          list(range = c(30, 49), color = "#fff3cd"),
          list(range = c(50, 100), color = "#f8d7da")
        ),
        threshold = list(
          line = list(color = "red", width = 4),
          thickness = 0.75,
          value = 50
        )
      )
    ) %>%
      layout(margin = list(l=20, r=30, b=20, t=50))
  })
  
  # Plot: Abstract Heart Visualization using ggplot2
  output$heart_visualization <- renderPlot({
    lvot_gradient <- sim_state$current_lvot_gradient # Use the directly updated reactive value
    lv_thickness <- sim_state$lv_thickness
    
    lvot_color <- case_when(
      lvot_gradient >= 50 ~ "red",
      lvot_gradient >= 30 ~ "orange",
      TRUE ~ "green"
    )
    lvot_alpha <- min(1, lvot_gradient / 100 + 0.2)
    
    lv_fill_color <- case_when(
      lv_thickness >= 20 ~ "#8B0000",
      lv_thickness >= 15 ~ "#DC143C",
      TRUE ~ "#FF6347"
    )
    
    ggplot() +
      geom_polygon(data = data.frame(x = c(0, 2, 2, 0), y = c(-2, -2, 0, 0)),
                   aes(x = x, y = y), fill = lv_fill_color, color = "black", alpha = 0.8) +
      geom_rect(aes(xmin = 1.5, xmax = 2.5, ymin = 0, ymax = 0.5),
                fill = lvot_color, alpha = lvot_alpha, color = "black", size = 1) +
      annotate("text", x = 2, y = 0.75, label = paste("LVOT:", round(lvot_gradient, 1), "mmHg"),
               color = "black", size = 5, fontface = "bold") +
      annotate("text", x = 1, y = -1, label = paste("LV Thickness:", round(lv_thickness, 1), "mm"),
               color = "white", size = 4, fontface = "bold") +
      labs(title = "Abstract Heart View (LVOT & Wall Thickness)") +
      theme_void() +
      theme(plot.title = element_text(hjust = 0.5, size = 16, face = "bold"),
            panel.background = element_rect(fill = "#e0f2f7", color = NA)) +
      coord_fixed(ratio = 1)
  })
  
  # Plot: Symptom Severity Over Time using Plotly
  output$symptom_plot <- renderPlotly({
    req(nrow(sim_state$symptom_data) > 0)
    symptom_long <- tidyr::pivot_longer(sim_state$symptom_data, -Time, names_to = "Symptom", values_to = "Severity")
    
    p <- ggplot(symptom_long, aes(x = Time, y = Severity, color = Symptom, group = Symptom)) +
      geom_line(linewidth = 1.2) + # Changed size to linewidth
      geom_point(size = 2, alpha = 0.8) +
      scale_color_manual(values = c("Dyspnea" = "#1f77b4", "ChestPain" = "#ff7f0e", "Syncope" = "#2ca02c")) +
      labs(title = "Symptom Severity Over Time (0-10 Scale)",
           x = "Simulation Step",
           y = "Severity Score") +
      theme_minimal() +
      theme(plot.title = element_text(hjust = 0.5, size = 18, face = "bold"),
            axis.title = element_text(size = 14),
            axis.text = element_text(size = 12),
            legend.position = "bottom",
            legend.title = element_blank()) +
      ylim(0, 10)
    
    ggplotly(p) %>%
      layout(hovermode = "x unified")
  })
  
  # Output: Symptom Text Summary
  output$symptom_text <- renderPrint({
    current_dyspnea <- min(10, (sim_state$current_lvot_gradient / 10) + (sim_state$stress_level * 0.5))
    current_chest_pain <- min(10, (sim_state$current_lvot_gradient / 15) + (sim_state$lv_thickness / 5))
    current_syncope <- ifelse(sim_state$current_lvot_gradient > 50 && sim_state$stress_level > 5,
                              min(10, (sim_state$current_lvot_gradient - 50) / 5 + (sim_state$stress_level - 5)),
                              0)
    
    if (!sim_state$has_symptoms) {
      cat("Patient is currently asymptomatic (as indicated by user input).\n")
      cat("\nEven asymptomatic patients may require monitoring and risk assessment.\n")
    } else {
      cat("Dyspnea (Shortness of Breath):", round(current_dyspnea, 1), "/10\n")
      cat("Chest Pain:", round(current_chest_pain, 1), "/10\n")
      cat("Syncope (Fainting):", round(current_syncope, 1), "/10\n")
      
      if (current_dyspnea > 7 || current_chest_pain > 7 || current_syncope > 5) {
        cat("\nClinical Note: Patient is experiencing significant and potentially debilitating symptoms. This level of severity often warrants aggressive intervention, such as septal reduction therapy (myectomy or alcohol septal ablation) if medical therapy fails. Consider the impact on quality of life and daily activities.\n")
      } else if (current_dyspnea > 3 || current_chest_pain > 3) {
        cat("\nClinical Note: Patient has mild to moderate symptoms. These symptoms, while not immediately life-threatening, can significantly impact daily life. Optimization of medical therapy (e.g., beta-blockers, disopyramide) is usually the first step. Regular follow-up is crucial.\n")
      } else {
        cat("\nClinical Note: Patient is currently well-controlled symptomatically. This suggests good response to current management strategies or a less severe initial presentation. Continue monitoring for any changes or progression of symptoms.\n")
      }
    }
  })
  
  # Helper function to calculate a simplified Sudden Cardiac Death (SCD) risk score
  calculate_scd_risk <- function(risk_factors, lvot_gradient, lv_thickness) {
    score <- 0
    if ("Family history of SCD" %in% risk_factors) score <- score + 2
    if ("Prior unexplained syncope" %in% risk_factors) score <- score + 3
    if ("Non-sustained VT on Holter" %in% risk_factors) score <- score + 2
    if ("Abnormal blood pressure response to exercise" %in% risk_factors) score <- score + 1
    if ("Massive LV hypertrophy (>=30mm)" %in% risk_factors) score <- score + 3
    
    if (lvot_gradient >= 50) score <- score + 1
    if (lv_thickness >= 30) score <- score + 1
    return(score)
  }
  
  # Output: SCD Risk Percentage text
  output$scd_risk_percentage <- renderText({
    risk_score <- calculate_scd_risk(sim_state$risk_factors_selected, sim_state$current_lvot_gradient, sim_state$lv_thickness)
    percentage <- min(10, risk_score * 0.8)
    paste0(round(percentage, 1), "%")
  })
  
  # Plot: SCD Risk Gauge using ggplot2
  output$risk_gauge <- renderPlot({
    risk_score <- calculate_scd_risk(sim_state$risk_factors_selected, sim_state$current_lvot_gradient, sim_state$lv_thickness)
    percentage <- min(10, risk_score * 0.8)
    
    # Define the width of the gauge band
    gauge_band_width <- 0.5
    
    ggplot() +
      # Background arc for the gauge (full circle)
      geom_rect(aes(xmin = 0, xmax = 10, ymin = 0, ymax = gauge_band_width), fill = "lightgray") +
      # Foreground arc representing the current risk percentage, colored by risk level
      geom_rect(aes(xmin = 0, xmax = percentage, ymin = 0, ymax = gauge_band_width,
                    fill = factor(case_when(
                      percentage >= 6 ~ "High",
                      percentage >= 3 ~ "Intermediate",
                      TRUE ~ "Low"
                    ), levels = c("Low", "Intermediate", "High")))) +
      scale_fill_manual(values = c("Low" = "green", "Intermediate" = "orange", "High" = "red"), guide = "none") +
      # Text label for the percentage value
      annotate("text", x = percentage / 2, y = gauge_band_width / 2, # Position text in the middle of the band
               label = paste0(round(percentage, 1), "%"),
               size = 8, color = "black", fontface = "bold") +
      coord_polar(theta = "x", start = 0, direction = 1) + # Convert to polar coordinates for a gauge effect
      xlim(0, 10) + # Set x-axis limits for the gauge range
      ylim(-gauge_band_width, gauge_band_width) + # Adjust y-axis limits to control gauge appearance and hide center
      theme_void() + # Remove all default ggplot2 elements
      theme(plot.title = element_text(hjust = 0.5, size = 16, face = "bold"),
            panel.background = element_rect(fill = "#f0f2f5", color = NA)) # Match background color
  })
  
}

# Run the Shiny application
shinyApp(ui = ui, server = server)
