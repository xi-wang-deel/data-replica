##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:10/24/23;;
## Updated date:10/24/23;;
## Description:'Derived table for calculating the average equipment per organization';;

#}


view: provided_equipment_count_per_org {
  derived_table: {
    sql: SELECT
          ORGANIZATION_ID AS "provided_equipments.organization_id",
          COUNT(DISTINCT EQUIPMENT_ID) AS "provided_equipments.count_equipments"
      FROM
          DBT_DEEL_EXTRA.PROVIDED_EQUIPMENTS AS provided_equipments
      GROUP BY
          1
      ORDER BY
          2 DESC ;;
  }

  measure: count {
    type: count
    drill_fields: [detail*]
  }


  dimension: provided_equipments_organization_id {
    type: number
    sql: ${TABLE}."provided_equipments.organization_id" ;;
  }

  dimension: provided_equipments_count_equipments {
    type: number
    sql: ${TABLE}."provided_equipments.count_equipments" ;;
  }


  set: detail {
    fields: [
        provided_equipments_organization_id,
  provided_equipments_count_equipments
    ]
  }
}
