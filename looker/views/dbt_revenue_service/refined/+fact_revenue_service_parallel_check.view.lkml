include: "/looker/views/dbt_revenue_service/base/fact_revenue_service_parallel_check.view.lkml"

view: +fact_revenue_service_parallel_check {

  ############
  #---SETS---#
  ############

  #{
  #}

  #########################
  #---CUSTOM DIMENSIONS---#
  #########################

  #{
  dimension: invoice_has_revenue {
    type: yesno
    sql: (${TABLE}.revenue_fr != 0) or (${TABLE}.revenue_rs != 0) ;;
    description: "Yes if revenue is not $0 in either revenue FR or RS."
  }

  dimension: match_source_category {
    type: string
    sql: case
          when ${revenue_match} and ${source}='both' then '1. Full Match'
          when ${source}='both' then '2. IDs and Date Match, Revenue Mismatch'
          when ${source}='fact_revenues' then '3. Only found in Fact Revenues'
          when ${source}='revenue_service' then '4. Only found in Revenue Service'
          else 'Other'
         end ;;
    description:
      "Simple string to describe if the revenue matches and the source of the data.
       CASE 1: Full match is when the 1. Invoice ID, 2. Revenue Stream ID, 3. Revenue Date, 4. Revenue Amount all match.
       CASE 2: IDs and Date Match is when 1-3 match, but Revenue does not.
       CASE 3 & 4: Only one source has the details found in 1-3.
      "
  }
  #}

  #########################
  #--- CUSTOM MEASURES ---#
  #########################

  #{
  measure: pct_revenue_fr_to_rs {
    type: number
    value_format_name: percent_1
    label: "Pct Revenue FR vs RS"
    sql: div0(${revenue_rs}, ${revenue_fr}) ;;
    description: "Revenue RS divided by Revenue FR. Ideally it is 100% (when RS and FR are an exact match). This defaults to 0% if Revenue FR is $0."
  }

  measure: count_distinct_revenue_dates {
    type: count_distinct
    sql: ${revenue_date} ;;
    description: "Counts the number of distinct revenues dates (this model uses Finance Recognition Date)."
  }
  #}
}
