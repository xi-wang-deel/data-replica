include: "/looker/views/dbt_invoices/base/fact_invoice_summary_reports.view.lkml"

view: +fact_invoice_summary_reports {


##################
#---VIEW ADMIN---#
##################

## Owner: Bohdan Karasov
## Created date: 05/21/24
## Updated date: 05/21/24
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
    sql: div0(${count_mismatched_reports_counts}, ${count}) ;;
    description: "The share of invoice summary reports with mismathed total counts of invoices between report and analytics DB"
    drill_fields: [detail*]
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
