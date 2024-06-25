include: "/looker/views/dbt_invoices/base/fact_invoice_summary_reports.view.lkml"

view: +fact_invoice_summary_reports {


##################
#---VIEW ADMIN---#
##################

## Owner: Bohdan Karasov
## Created date: 05/21/24
## Updated date: 06/05/24
## Description: Table for storing comparison between invoice summary report data from the platform and invoice platform data

##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{


#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_summary_reports {
    type: count_distinct
    sql: ${invoice_summary_report_id} ;;
    description: "The number of unique invoice summary reports"
    drill_fields: [detail*]
  }

  measure: count_mismatched_reports_counts {
    type: count_distinct
    sql: ${invoice_summary_report_id} ;;
    description: "The number of invoice summary reports with mismathed total counts of invoices between report and analytics DB"
    filters: [is_counts_equal: "no"]
    drill_fields: [detail*]
  }

  measure: pct_mismatched_reports_counts {
    type: number
    value_format_name: percent_1
    sql: div0(${count_mismatched_reports_counts}, ${count_summary_reports}) ;;
    description: "The share of invoice summary reports with mismathed total counts of invoices between report and analytics DB"
    drill_fields: [detail*]
  }

  measure: count_mismatched_reports_amounts {
    type: count_distinct
    sql: ${invoice_summary_report_id} ;;
    description: "The number of invoice summary reports with mismathed total amounts of invoices between report and analytics DB"
    filters: [is_total_amount_equal: "no"]
    drill_fields: [detail*]
  }

  measure: pct_mismatched_reports_amounts {
    type: number
    value_format_name: percent_1
    sql: div0(${count_mismatched_reports_amounts}, ${count_summary_reports}) ;;
    description: "The share of invoice summary reports with mismathed total amounts of invoices between report and analytics DB"
    drill_fields: [detail*]
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
