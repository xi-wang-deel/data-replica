view: fact_worker_org_structure_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_hr.fact_worker_org_structure_monthly
   -- if prod -- analytics.dbt_deel_hr.fact_worker_org_structure_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GUILLERMO_GARCIA' ;;
## Created date:07/23/24;;
## Updated date:07/23/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: month {
    type: date
    sql: ${TABLE}.month ;;
    description: "Month of the data"
  }

  dimension: orgs_with_50pct_assigned_managers {
    type: number
    sql: ${TABLE}.orgs_with_50pct_assigned_managers ;;
    description: ""
  }

  dimension: average_pct_workers_with_assigned_managers {
    type: number
    sql: ${TABLE}.average_pct_workers_with_assigned_managers ;;
    description: ""
  }

  dimension: median_pct_workers_with_assigned_managers {
    type: number
    sql: ${TABLE}.median_pct_workers_with_assigned_managers ;;
    description: ""
  }

  dimension: count_orgs_with_50pct_workers_assigned_structure {
    type: number
    sql: ${TABLE}.count_orgs_with_50pct_workers_assigned_structure ;;
    description: ""
  }

  dimension: active_orgs_on_month {
    type: number
    sql: ${TABLE}.active_orgs_on_month ;;
    description: ""
  }

  dimension: orgs_which_meet_okr_criteria {
    type: number
    sql: ${TABLE}.orgs_which_meet_okr_criteria ;;
    description: ""
  }

  dimension: ratio_managers {
    type: number
    sql: ${TABLE}.ratio_managers ;;
    description: ""
  }

  dimension: ratio_workers_assigned {
    type: number
    sql: ${TABLE}.ratio_workers_assigned ;;
    description: ""
  }

  dimension: ratio_okr_criteria {
    type: number
    sql: ${TABLE}.ratio_okr_criteria ;;
    description: ""
  }

#}


##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
  }

#}

}
