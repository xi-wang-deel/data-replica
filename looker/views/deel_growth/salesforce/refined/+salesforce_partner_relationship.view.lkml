include: "../base/salesforce_partner_relationship.view.lkml"


view: +salesforce_partner_relationship {

  dimension: partner_opportunity_type{
    description: "Defines if a partner is Direct or Support in the opportunity"
    group_label: "Opportunity Dimension"
    type: string
    sql: case when ${TABLE}."TYPE" in ('Partner - Direct','Partner - Re-attribution','Partner - Expansion') then 'Direct'
    when ${TABLE}."TYPE" in ('Partner - Support - Expansion','Partner - Opportunity Support') then 'Support'
    end;;
  }

  dimension: partner_opportunity_lifecycle{
    description: "Defines if the partner lifecycle is New Business or Expansion"
    group_label: "Opportunity Dimension"
    type: string
    sql: case when ${TABLE}."TYPE" in ('Partner - Direct','Partner - Re-attribution','Partner - Opportunity Support') then 'New Business'
          when ${TABLE}."TYPE" in ('Partner - Support - Expansion','Partner - Expansion') then 'Expansion'
          end;;
  }


}
