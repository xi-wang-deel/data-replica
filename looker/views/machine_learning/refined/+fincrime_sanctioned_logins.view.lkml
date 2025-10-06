include: "../base/fincrime_sanctioned_logins.view.lkml"

view: +fincrime_sanctioned_logins {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_machine_learning.fincrime_sanctioned_logins
    -- if prod -- analytics.dbt_machine_learning.fincrime_sanctioned_logins
    ;;
  
##################
#---VIEW ADMIN---#
##################
  
## Owner: Mattia Bolognesi
## Created date: 2025-05-22
## Updated date: 2025-05-22
## Description: This model displays sanctioned login activity for fincrime analysis
  
  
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

##################
#---DIMENSIONS---#
##################

#{
  dimension: month_login {
    description:"Login month"
    type: date
    sql: ${TABLE}.month_login ;;
  }
#}
  
#################
#--- MEASURES ---#
#################
  
#{
  measure: total_num_logins {
    type: sum
    sql: ${num_logins} ;;
    description: "Sum of logins"
    drill_fields: [profile_id, ip_country, profile_type, month_login]
  }
#}
  
#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################
  
#{
#}
  
}