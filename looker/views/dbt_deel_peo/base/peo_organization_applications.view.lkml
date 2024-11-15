view: peo_organization_applications {
  sql_table_name:
   -- if dev -- dev_analytics.peo.peo_organization_applications
   -- if prod -- analytics.peo.peo_organization_applications
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:05/14/24;;
## Updated date:05/14/24;;
## Description:" Table to store all PEO organization applications. Each row represents an organization's application to the PEO Solution. There is a 1:1 relationship between organizations and applications. ";;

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

  dimension: peo_organization_application_id {
    type: number
    sql: ${TABLE}.peo_organization_application_id ;;
    description: "Unique identifier for PEO Organization Application"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization id to have the relation between the backend Deel organization and the prisma application"
  }

  dimension: legal_entity_public_id {
    type: string
    sql: ${TABLE}.legal_entity_public_id ;;
    description: "Legal Entity Public Id. Can be joined to Legal Entities table."
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Client Application status"
  }

  dimension: has_epli_insurance {
    type: yesno
    sql: ${TABLE}.has_epli_insurance ;;
    description: "Has EPLI Insurance (Employment Practices Liability Insurance)"
  }

  dimension: is_new_entity_creation_required {
    type: yesno
    sql: ${TABLE}.is_new_entity_creation_required ;;
    description: "Needs a new entity creation"
  }

  dimension: is_medical_dental_vision_enabled {
    type: yesno
    sql: ${TABLE}.is_medical_dental_vision_enabled ;;
    description: "Flag indicating if Medical / Dental / Vision benefits are enabled"
  }

  dimension: is_compensation_insurance_enabled {
    type: yesno
    sql: ${TABLE}.is_compensation_insurance_enabled ;;
    description: "Flag indicating if Compensation Insurance benefit is enabled"
  }

  dimension: is_401_retirement_enabled {
    type: yesno
    sql: ${TABLE}.is_401_retirement_enabled ;;
    description: "Flag indicating if 401k Retirement benefit is enabled"
  }

  dimension_group: peo_start_date {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.peo_start_date ;;
    description: "Date of the PEO start"
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when PEO Organization Application was created"
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when PEO Organization Application was last updated"
  }

  dimension: services {
    type: string
    sql: ${TABLE}.services ;;
    description: "PEO services"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
