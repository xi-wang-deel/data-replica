
view: dim_department_lookup {
  sql_table_name: 
   -- if dev -- people_dev_analytics.dbt_dbt_admin.dim_department_lookup
   -- if prod -- people_analytics.dbt_dbt_admin.dim_department_lookup
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MARLON_MORO' ;;
## Created date:07/10/24;;
## Updated date:07/10/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: department_hr {
    type: string
    sql: ${TABLE}.department_hr ;;
    description: "Name of the Deparment"
  }

  dimension: control_mapping {
    type: string
    sql: ${TABLE}.control_mapping ;;
    description: "Name of the Control Mapping"
  }

#}

}
