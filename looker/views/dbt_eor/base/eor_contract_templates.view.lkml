view: eor_contract_templates {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_eor.eor_contract_templates
   -- if prod -- analytics.dbt_eor.eor_contract_templates
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:05/09/24;;
## Updated date:05/09/24;;
## Description:'';;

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
#---DIMENSIONS---#
##################

#{

  dimension: template_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.template_id ;;
    description: "Template ID"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID that template belongs to"
  }

  dimension: deel_entity_id {
    type: number
    sql: ${TABLE}.deel_entity_id ;;
    description: "Deel EOR entity id"
  }

  dimension: template_name {
    type: string
    sql: ${TABLE}.template_name ;;
    description: "Full name of the template"
  }

  dimension: template_type {
    type: string
    sql: ${TABLE}.template_type ;;
    description: "Name of template"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of template"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "Country code"
  }

  dimension: region_name {
    type: string
    sql: ${TABLE}.region_name ;;
    description: "Name of region where the template applies"
  }

  dimension: legal_owner_name {
    type: string
    sql: ${TABLE}.legal_owner_name ;;
    description: "Name seen in profile of Legal Owner of the template"
  }

  dimension: language {
    type: string
    label: "Secondary Language"
    sql: ${TABLE}.language ;;
    description: "Secondary language of template"
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "Name of organization using the template"
  }

  dimension: is_auto_send_out_enabled {
    type: yesno
    sql: ${TABLE}.is_auto_send_out_enabled ;;
    description: "Enable auto send-out for this EA template"
  }

  dimension: is_bilingual {
    type: yesno
    sql: ${TABLE}.is_bilingual ;;
    description: "Flag indicating if the contract template includes a secondary language"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    description: "Count the number of templates"
    drill_fields: [detail*]
  }

#}

}
