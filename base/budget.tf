# Budget = ALERT only, it does NOT stop spending.
# Lives on the billing account, filtered to this project.
# Emails go to billing account admins (you).
resource "google_billing_budget" "lab" {
  billing_account = var.billing_account_id
  display_name    = google_project.this.project_id

  budget_filter {
    projects = ["projects/${google_project.this.number}"]

    # Count real usage even if free-trial credits cover it.
    credit_types_treatment = "EXCLUDE_ALL_CREDITS"
  }

  amount {
    specified_amount {
      units = tostring(var.budget_amount)
    }
  }

  # With budget_amount = 1 → alerts at 0.01, 0.50, 1.00
  threshold_rules {
    threshold_percent = 0.01
  }
  threshold_rules {
    threshold_percent = 0.5
  }
  threshold_rules {
    threshold_percent = 1.0
  }
  threshold_rules {
    threshold_percent = 1.0
    spend_basis       = "FORECASTED_SPEND"
  }

  depends_on = [google_project_service.apis]
}
