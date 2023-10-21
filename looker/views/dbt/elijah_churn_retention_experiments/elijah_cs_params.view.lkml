view: elijah_cs_params {

    parameter: kpi_grouping_option {
      group_label: "KPI Parameters"
      type: unquoted
      allowed_value: {label: "Aggregate" value: "None"}
      allowed_value: {label: "CS Tier" value: "CS_Tier"}
      allowed_value: {label: "Company Segment" value: "Company_Segment"}
      allowed_value: {label: "Company Size" value: "Company_Size"}
      allowed_value: {label: "CSM" value: "CSM"}
      allowed_value: {label: "Company Region" value: "Region"}
      allowed_value: {label: "Company Sub Region" value: "Sub_Region"}
    }

    parameter: kpi_graph_type {
      group_label: "KPI Parameters"
      type: unquoted
      allowed_value: {label: "Logo Retention" value: "Logo_Retention"}
      allowed_value: {label: "Logo Churn" value: "Logo_Churn"}
      allowed_value: {label: "MRR Retention" value: "MRR_Retention"}
      allowed_value: {label: "MRR Churn" value: "MRR_Churn"}
      allowed_value: {label: "Net Revenue Retention" value: "Net_Revenue_Retention"}
    }

    parameter: cohort_value_type {
      group_label: "Cohort Parameters"
      type: unquoted
      allowed_value: { label: "Logo Retention" value: "Logo_Retention"}
      allowed_value: {label: "Revenue Retention" value: "Revenue_Retention"}
    }

    parameter: cohort_phase_type {
      group_label: "Cohort Parameters"
      type: string
      allowed_value: { value: "Monthly" }
      allowed_value: { value: "CS Phases" }
      allowed_value: { value: "Sales Phases" }
    }

    parameter: churn_metric_param {
      group_label: "Churn/Return Parameters"
      type: unquoted
      allowed_value: {label: "Logo & MRR" value: "logomrr"}
      allowed_value: {label: "Logo" value: "logo"}
      allowed_value: {label: "MRR" value: "mrr"}
      allowed_value: {label: "Avg Months till Return" value: "monthstillreturn"}
    }

  }
