include: "/looker/views/dbt_deel_extra/base/provided_equipments.view.lkml"

view: +provided_equipments {

##################
#---VIEW ADMIN---#
##################

#{

 ## Data Owner: Isin Pesch, Contractor Data Team
 ## Slack Channel ID: C0609TD9C6N
 ## DEV Owner: Miguel Saraiva, Extra Team
 ## Final model for details of the provided equipments by the clients. These are equipments that are not hofy.

#}


##################
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      organization_id,
      status,
      equipment_contract_status,
      equipment_contract_created_at_date,
      type
    ]
  }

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

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count distinct organizations"
  }


  measure: count_equipments {
    type: count_distinct
    sql: ${equipment_id} ;;
    drill_fields: [detail*]
    description: "Count distinct equipments"
  }


  measure: count_equipment_contracts {
    type: count_distinct
    sql: ${contract_id} ;;
    drill_fields: [detail*]
    description: "Count distinct equipment contracts"
  }

  measure: count_devices {
    type: count_distinct
    sql: ${device_id} ;;
    drill_fields: [detail*]
    description: "Count distinct devices"
  }


  measure: average_equipment_count_per_org {
    type:  average
    sql:
    SELECT
    "provided_equipments.count_equipments"
    FROM (
      SELECT
      ORGANIZATION_ID AS "provided_equipments.organization_id",
      COUNT(DISTINCT EQUIPMENT_ID) AS "provided_equipments.count_equipments"
      FROM
      DBT_DEEL_EXTRA.PROVIDED_EQUIPMENTS AS provided_equipments
      GROUP BY
      1
      ORDER BY
      2 DESC
    );;
    description: "Average number of equipment per organization"
  }

  measure: average_equipment_count_per_contract {
    type:  average
    sql:
    SELECT
    "provided_equipments.contract_id"
    FROM (
      SELECT
      CONTRACT_ID AS "provided_equipments.contract_id",
      COUNT(DISTINCT EQUIPMENT_ID) AS "provided_equipments.count_equipments"
      FROM
      DBT_DEEL_EXTRA.PROVIDED_EQUIPMENTS AS provided_equipments
      GROUP BY
      1
      ORDER BY
      2 DESC
    );;
    description: "Average number of equipment per contract (worker)"
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
