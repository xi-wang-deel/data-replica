##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:11/17/23;;
## Updated date:11/17/23;;
## Description:'Derived table for calculating the average equity per hris profile';;

#}


view: equities_count_per_hris_profile {
  derived_table: {
    sql: SELECT
          HRIS_PROFILE_ID AS "equities.hris_profile_id",
          COUNT(DISTINCT EQUITY_ID) AS "equities.count_equities"
      FROM
          DBT_DEEL_EXTRA.EQUITIES AS equities
      GROUP BY
          1
      ORDER BY
          2 DESC ;;
  }

  measure: count {
    type: count
    drill_fields: [detail*]
  }


  dimension: equities_hris_profile_id {
    type: number
    sql: ${TABLE}."equities.hris_profile_id" ;;
  }

  dimension: equities_count_equities {
    type: number
    sql: ${TABLE}."equities.count_equities" ;;
  }


  set: detail {
    fields: [
      equities_hris_profile_id,
      equities_count_equities
    ]
  }
}
