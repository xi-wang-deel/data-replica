view: rpt_usc_contractors {
  sql_table_name: 
   -- if dev -- dev_analytics.rpt_payments.rpt_usc_contractors
   -- if prod -- analytics.rpt_payments.rpt_usc_contractors
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'CARLOS_LOPEZ' ;;
## Created date:08/27/25;;
## Updated date:08/27/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################
    
#{

  dimension: profile_id {
    type: string
    sql: ${TABLE}.profile_id ;;
    description: "Primary key - Id of the profile. It has to be unique"
  }

  dimension: company_type {
    type: string
    sql: ${TABLE}.company_type ;;
    description: "Type of the company to which this profile belongs"
  }

  dimension: legal_status {
    type: string
    sql: ${TABLE}.legal_status ;;
    description: "Legal status of the contractor's company"
  }

  dimension: profile_country {
    type: string
    sql: ${TABLE}.profile_country ;;
    description: "Country code of the profile"
  }

  dimension: citizen_country {
    type: string
    sql: ${TABLE}.citizen_country ;;
    description: "Country of citizenship of the contractor"
  }

  dimension: residential_country {
    type: string
    sql: ${TABLE}.residential_country ;;
    description: "Country of residence of the contractor"
  }

  dimension: tax_residence_country {
    type: string
    sql: ${TABLE}.tax_residence_country ;;
    description: "Tax residence country of the contractor"
  }

  dimension: address {
    type: string
    sql: ${TABLE}.address ;;
    description: "Street of profile registration"
  }

  dimension: state {
    type: string
    sql: ${TABLE}.state ;;
    description: "State of residence of the contractor"
  }

  dimension: kyc {
    type: string
    sql: ${TABLE}.kyc ;;
    description: "KYC status. Current values are approved, suspected, rejected, trusted or no status - null"
  }

  dimension: sanctions_screening_status {
    type: string
    sql: ${TABLE}.sanctions_screening_status ;;
    description: "Sanctions screening status of the contractor that has this contract which is given in the profile page of the contractor"
  }

  dimension: has_alviere_wallet {
    type: yesno
    sql: ${TABLE}.has_alviere_wallet ;;
    description: "Flags if the contractor has an alviere wallet"
  }

  dimension: is_paid_l90d {
    type: yesno
    sql: ${TABLE}.is_paid_l90d ;;
    description: "Flags if the contractor has been paid in the last 90 days"
  }

  measure: paid_amount_usd_l90d {
    type: sum
    sql: ${TABLE}.paid_amount_usd_l90d ;;
    description: "Total amount paid in USD in the last 90 days"
  }

  measure: total_us_clients {
    type: sum
    sql: ${TABLE}.total_us_clients ;;
    description: "Number of total US clients in the profile"
  }

  measure: total_non_us_clients {
    type: sum
    sql: ${TABLE}.total_non_us_clients ;;
    description: "Number of total non US clients in the profile"
  }

#}

}