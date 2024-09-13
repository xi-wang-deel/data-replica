view: derived_third_parties_calendar_by_country {
derived_table: {
  sql: select tp.third_party_country,
             count(distinct c.liabilities_calendar_id) as count_calendars,
             case when count(distinct liabilities_calendar_id) > 0 then true else false end as calendar_adopted_flag

      from dbt_payroll.dim_third_parties tp
      left join dbt_payroll.fact_third_party_liabilities_calendar c
      on tp.third_party_id = c.third_party_id
      group by 1 ;;
}


dimension: third_party_country {
  type: string
  primary_key: yes
  sql: ${TABLE}."THIRD_PARTY_COUNTRY" ;;
}

measure: count_calendars {
  type: sum
  sql: ${TABLE}."COUNT_CALENDARS" ;;
}

dimension: calendar_adopted_flag {
  type: yesno
  sql: ${TABLE}."CALENDAR_ADOPTED_FLAG" ;;
}

measure: count_countries_adopted_calendar {
  type: count_distinct
  sql: ${TABLE}."THIRD_PARTY_COUNTRY" ;;
  filters: [ calendar_adopted_flag: "yes"]
  drill_fields: [third_party_country, count_calendars]
}

}
