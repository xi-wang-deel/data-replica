include: "/looker/views/dbt_postgres_rds/base/fact_admin_role_requests.view.lkml"
view: +fact_admin_role_requests {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PENKO_ATANASCHEV' ;;
## Created date:10/18/23;;
## Updated date:10/18/23;;
## Description:'Data Owner: Penko Atanaschev, Product analyst
# Slack Channel ID: C034Z0KT8BB
#
# Dev Owner: Internal tools team - Konstantin Mikhaliukovich
#
# This model represents gets all the requests for access for our Admin tool.
# Each row is a new request.
# Moving forward anyone who wants access to Admin will follow the access flow in Slack, which will create a new request here.\n';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---CUSTOM DIMENSIONS---#
##################

#{

  dimension: requests_solved_withing_72h {
    label: "Requests solved withing 72h"
    type: yesno
    sql: case when ${fact_admin_role_requests.time_spent_on_approval_or_rejection} <= 72 then 'true' else 'false' end  ;;
    drill_fields: [detail*]
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_distinct_requests_solved_withing_72h {
    label: "Count distinct Requests solved withing 72h"
    type: count_distinct
    sql: case when ${requests_solved_withing_72h} = 'true' then ${fact_admin_role_requests.admin_role_request_id} end  ;;
    drill_fields: [detail*]
  }

  measure: requests_solved_withing_72h_over_all_requests {
    label: "Requests solved withing 72h over total requests - ratio"
    type: number
    value_format: "0.0%"
    sql: ${count_distinct_requests_solved_withing_72h} / nullif(${fact_admin_role_requests.total_requests},0)  ;;
    drill_fields: [detail*]
  }

#}

}
