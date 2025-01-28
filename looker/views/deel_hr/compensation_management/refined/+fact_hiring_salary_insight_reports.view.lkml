include: "/looker/views/deel_hr/compensation_management/base/fact_hiring_salary_insight_reports.view.lkml"
view: +fact_hiring_salary_insight_reports {

##################
#---VIEW ADMIN---#
##################

## Owner: Hannah Webb
## Created date: 2024-01-27
## Updated date: 2024-01-27
## Description: Expands on the base view of fact_hiring_salary_insight_reports


##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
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
  measure: count {
    group_label: "Counts"
    type: count
    description: "Count of hiring salary insight reports"
  }

  measure: count_organizations {
    group_label: "Counts"
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count of distinct organizations"
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
