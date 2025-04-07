include: "../base/fact_growth_leads.view.lkml"
view: +fact_growth_leads {

##################
#------SETS------#
##################

#{

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{
#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: count_lead_emails {
    type: count_distinct
    sql: ${lead_email} ;;
    description: "Count unique emails from leads"
  }

  measure: distinct_prospects {
    type: count_distinct
    sql: ${lead_email} ;;
    filters: {
      field: salesforce_prospects.prospect_created_date
      value: "-null"
    }
    description: "Count of distinct emails from fact_growth_leads where salesforce_prospects.prospect_date is not null"
  }
  measure: distinct_marketing_qualified {
    type: count_distinct
    sql: ${lead_email} ;;
    filters: {
      field: salesforce_prospects.marketing_qualified_date
      value: "-null"
    }
    description: "Distinct emails where marketing_qualified_date is not null"
  }

  measure: distinct_sales_ready {
    type: count_distinct
    sql: ${lead_email} ;;
    filters: {
      field: salesforce_prospects.sales_ready_date
      value: "-null"
    }
    description: "Distinct emails where sales_ready_date is not null"
  }

  measure: distinct_first_demo_occurred {
    type: count_distinct
    sql: ${lead_email} ;;
    filters: {
      field: salesforce_prospects.first_demo_occurred_date
      value: "-null"
    }
    description: "Distinct emails where first_demo_occurred_date is not null"
  }

  measure: distinct_sales_qualified {
    type: count_distinct
    sql: ${lead_email} ;;
    filters: {
      field: salesforce_prospects.sales_qualified_date
      value: "-null"
    }
    description: "Distinct emails where sales_qualified_date is not null"
  }

  measure: distinct_close_won {
    type: count_distinct
    sql: ${lead_email} ;;
    filters: {
      field: salesforce_prospects.closed_won_date
      value: "-null"
    }
    description: "Distinct emails where closed_won_date is not null"
  }
}
