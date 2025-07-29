include: "dim_country.view.lkml"

view: dim_country_extended {
  extends: [dim_country]

  dimension: payroll_region {
    sql: ${TABLE}.payroll_region ;;
    type: string
    description: "Region the country is in, as defined by the Payroll Ops team"
  }

  dimension: payroll_subregion {
    sql: ${TABLE}.payroll_subregion ;;
    type: string
    description: "Subregion the country is in, as defined by the Payroll Ops team"
  }

  dimension: payroll_region_tier {
    sql: ${TABLE}.payroll_region_tier ;;
    type: string
    description: "Tier of the region, defined by Payroll Ops team"
  }

}
