view: fincrime_sanctioned_logins {
  sql_table_name: 
   -- if dev -- dev_analytics.dbt_machine_learning.fincrime_sanctioned_logins
   -- if prod -- analytics.dbt_machine_learning.fincrime_sanctioned_logins
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'MATTIA_BOLOGNESI' ;;
## Created date:05/22/25;;
## Updated date:05/22/25;;
## Description:'This model display sanctioned login for fincrime purposes';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: source_login {
    type: string
    sql: ${TABLE}.source_login ;;
    description: "source login: amplitude or deel_admin"
  }

  dimension: ip_address {
    type: string
    sql: ${TABLE}.ip_address ;;
    description: "ip address of login"
  }

  dimension: month_login {
    type: date
    sql: ${TABLE}.month_login ;;
    description: "Login month"
  }

  dimension: ip_country {
    type: string
    sql: ${TABLE}.ip_country ;;
    description: "IP country location"
  }

  dimension: ip_region {
    type: string
    sql: ${TABLE}.ip_region ;;
    description: "IP region"
  }

  dimension: profile_id {
    type: string
    sql: ${TABLE}.profile_id ;;
    description: "Link to profile table"
  }

  dimension: num_logins {
    type: number
    sql: ${TABLE}.num_logins ;;
    description: "count of logins"
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}.profile_type ;;
    description: "The type of the profile - currently we have client, contractor, direct_employee, icp. EORs are defined by column is_employee"
  }

  dimension: citizen_country {
    type: string
    sql: ${TABLE}.citizen_country ;;
    description: "country of citizen"
  }

  dimension: first_name {
    type: string
    sql: ${TABLE}.first_name ;;
    description: "First name of the profile owner"
  }

  dimension: last_name {
    type: string
    sql: ${TABLE}.last_name ;;
    description: "Last name of the profile owner"
  }

  dimension: address_street {
    type: string
    sql: ${TABLE}.address_street ;;
    description: "street name of address"
  }

  dimension: address_city {
    type: string
    sql: ${TABLE}.address_city ;;
    description: "address city"
  }

  dimension: address_zip {
    type: string
    sql: ${TABLE}.address_zip ;;
    description: "ZIP / address"
  }

  dimension: address_country {
    type: string
    sql: ${TABLE}.address_country ;;
    description: "address country"
  }

#}

}