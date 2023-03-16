include: "fact_organization_activity.view"

view: org_activity_extend {

    extends: [fact_organization_activity]

###############<<<<<<<<<<<DYNAMIC MEASURES>>>>>>>>>>###############


    measure: d_total_contracts_payable {
      group_label: "Dynamic Measures"
      type: sum
      sql:
          case
            when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${TABLE}."TOTAL_CONTRACTS_PAYABLE_MTD"
            else ${TABLE}."TOTAL_CONTRACTS_PAYABLE"
          end;;
    }

    measure: d_eor_contracts_payable {
      group_label: "Dynamic Measures"
      type: sum
      sql:
          case
            when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${TABLE}."TOTAL_EOR_CONTRACTS_PAYABLE_MTD"
            else ${TABLE}."TOTAL_EOR_CONTRACTS_PAYABLE"
          end;;
    }

    measure: d_deel_eor_contracts_payable {
      group_label: "Dynamic Measures"
      type: sum
      sql:
          case
            when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${TABLE}."DEEL_EOR_CONTRACTS_PAYABLE_MTD"
            else ${TABLE}."DEEL_EOR_CONTRACTS_PAYABLE"
          end;;
    }

    measure: d_partner_eor_contracts_payable {
      group_label: "Dynamic Measures"
      type: sum
      sql:
          case
            when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${TABLE}."PARTNER_EOR_CONTRACTS_PAYABLE_MTD"
            else  ${TABLE}."PARTNER_EOR_CONTRACTS_PAYABLE"
          end;;
    }

    measure: d_affiliate_eor_contracts_payable {
      group_label: "Dynamic Measures"
      type: sum
      sql:
          case
            when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${TABLE}."AFFILIATE_EOR_CONTRACTS_PAYABLE_MTD"
            else ${TABLE}."AFFILIATE_EOR_CONTRACTS_PAYABLE"
          end;;
    }

    measure: d_free_eor_contracts_payable {
      group_label: "Dynamic Measures"
      type: sum
      sql:
          case
            when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${TABLE}."FREE_EOR_CONTRACTS_PAYABLE_MTD"
            else ${TABLE}."FREE_EOR_CONTRACTS_PAYABLE"
          end;;
    }


    measure: d_contractor_contracts_payable {
      group_label: "Dynamic Measures"
      type: sum
      sql:
          case
            when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${TABLE}."CONTRACTOR_CONTRACTS_PAYABLE_MTD"
            else ${TABLE}."CONTRACTOR_CONTRACTS_PAYABLE"
          end;;
    }

    measure: d_shield_contracts_payable {
      group_label: "Dynamic Measures"
      type: sum
      sql:
          case
            when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${TABLE}."SHIELD_CONTRACTS_PAYABLE_MTD"
            else ${TABLE}."SHIELD_CONTRACTS_PAYABLE"
          end;;
    }

    measure: d_new_total_contracts_payable {
      group_label: "Dynamic Measures"
      type: sum
      sql:
          case
            when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${TABLE}."NEW_TOTAL_CONTRACTS_PAYABLE_MTD"
            else ${h_new_total_contracts_payable}
          end;;
    }

    measure: d_new_eor_contracts_payable {
      group_label: "Dynamic Measures"
      type: sum
      sql:
          case
            when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${TABLE}."NEW_TOTAL_EOR_CONTRACTS_PAYABLE_MTD"
            else ${TABLE}."NEW_TOTAL_EOR_CONTRACTS_PAYABLE"
          end;;
    }

    measure: d_new_deel_eor_contracts_payable {
      group_label: "Dynamic Measures"
      type: sum
      sql:
          case
            when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${TABLE}."NEW_DEEL_EOR_CONTRACTS_PAYABLE_MTD"
            else ${TABLE}."NEW_DEEL_EOR_CONTRACTS_PAYABLE"
          end;;
    }

    measure: d_new_partner_eor_contracts_payable {
      group_label: "Dynamic Measures"
      type: sum
      sql:
          case
            when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${TABLE}."NEW_PARTNER_EOR_CONTRACTS_PAYABLE_MTD"
            else ${TABLE}."NEW_PARTNER_EOR_CONTRACTS_PAYABLE"
    end;;
    }

    measure: d_new_affiliate_eor_contracts_payable {
      group_label: "Dynamic Measures"
      type: sum
      sql:
          case
            when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${TABLE}."NEW_AFFILIATE_EOR_CONTRACTS_PAYABLE_MTD"
            else ${TABLE}."NEW_AFFILIATE_EOR_CONTRACTS_PAYABLE"
    end;;
    }

    measure: d_new_free_eor_contracts_payable {
      group_label: "Dynamic Measures"
      type: sum
      sql:
          case
            when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${TABLE}."NEW_FREE_EOR_CONTRACTS_PAYABLE_MTD"
            else ${TABLE}."NEW_FREE_EOR_CONTRACTS_PAYABLE"
    end;;
    }

    measure: d_new_contractor_contracts_payable {
      group_label: "Dynamic Measures"
      type: sum
      sql:
          case
            when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${TABLE}."NEW_CONTRACTOR_CONTRACTS_PAYABLE_MTD"
            else ${TABLE}."NEW_CONTRACTOR_CONTRACTS_PAYABLE"
    end;;
    }

    measure: d_new_shield_contracts_payable {
      group_label: "Dynamic Measures"
      type: sum
      sql:
          case
            when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${TABLE}."NEW_SHIELD_CONTRACTS_PAYABLE_MTD"
            else ${TABLE}."NEW_SHIELD_CONTRACTS_PAYABLE"
    end;;
    }

    measure: d_avg_revenue_per_org {
      type: number
      group_label: "Dynamic Measures"
      value_format: "$###,###.00"
      sql:
      case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${total_revenue_MTD}/NULLIF(${total_orgs_payable_mtd},0)
        else ${total_revenue}/NULLIF(${total_orgs_payable},0)
      end;;
    }


    measure: d_avg_eor_revenue_per_org {
      type: number
      group_label: "Dynamic Measures"
      value_format: "$###,###.00"
      sql:
       case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${eor_revenue_MTD}/NULLIF(${eor_orgs_payable_mtd},0)
        else ${eor_revenue}/NULLIF(${eor_orgs_payable},0)
    end;;
    }

    measure: d_avg_contractor_revenue_per_org {
      type: number
      group_label: "Dynamic Measures"
      value_format: "$###,###.00"
      sql:
       case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${contractor_revenue_MTD}/NULLIF(${contractor_orgs_payable_mtd},0)
        else ${contractor_revenue}/NULLIF(${contractor_orgs_payable},0)
    end;;

    }

    measure: d_avg_shield_revenue_per_org {
      type: number
      group_label: "Dynamic Measures"
      value_format: "$###,###.00"
      sql:
       case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${shield_revenue_MTD}/NULLIF(${shield_orgs_payable_mtd},0)
        else ${shield_revenue}/NULLIF(${shield_orgs_payable},0)
    end;;
    }

    measure: d_avg_revenue_per_contract {
      type: number
      group_label: "Dynamic Measures"
      value_format: "$###,###.00"
      sql:
       case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${total_revenue_MTD}/NULLIF(${total_contracts_payable_mtd},0)
        else ${total_revenue}/NULLIF(${total_contracts_payable},0)
    end;;
    }

    measure: d_avg_eor_revenue_per_contract {
      type: number
      group_label: "Dynamic Measures"
      value_format: "$###,###.00"
      sql:
       case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${eor_revenue_MTD}/NULLIF(${total_eor_contracts_payable_mtd},0)
        else ${eor_revenue}/NULLIF(${eor_contracts_payable},0)
    end;;
    }

    measure: d_avg_contractor_revenue_per_contract {
      type: number
      group_label: "Dynamic Measures"
      value_format: "$###,###.00"
      sql:
       case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${contractor_revenue_MTD}/NULLIF(${contractor_contracts_payable_mtd},0)
        else ${contractor_revenue}/NULLIF(${contractor_contracts_payable},0)
    end;;
    }

    measure: d_avg_shield_revenue_per_contract {
      type: number
      group_label: "Dynamic Measures"
      value_format: "$###,###.00"
      sql:
       case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${shield_revenue_MTD}/NULLIF(${shield_contracts_payable_mtd},0)
        else ${shield_revenue}/NULLIF(${shield_contracts_payable},0)
    end;;
    }

  measure: d_total_revenue {
    type: number
    group_label: "Dynamic Measures"
    value_format: "$###,###.00"
    sql:
       case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${h_total_revenue_mtd}
        else ${h_total_revenue}
    end;;
  }

  measure: d_eor_revenue {
    type: number
    group_label: "Dynamic Measures"
    value_format: "$###,###.00"
    sql:
       case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${h_eor_revenue_mtd}
        else ${h_eor_revenue}
    end;;
  }

  measure: d_contractor_revenue {
    type: number
    group_label: "Dynamic Measures"
    value_format: "$###,###.00"
    sql:
       case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${h_contractor_revenue_mtd}
        else ${h_contractor_revenue}
    end;;
  }

  measure: d_fintech_revenue {
    type: number
    group_label: "Dynamic Measures"
    value_format: "$###,###.00"
    sql:
       case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${h_fintech_revenue_mtd}
        else ${h_fintech_revenue}
    end;;
  }

  measure: d_shield_revenue {
    type: number
    group_label: "Dynamic Measures"
    value_format: "$###,###.00"
    sql:
       case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${h_shield_revenue_mtd}
        else ${h_shield_revenue}
    end;;
  }

  measure: d_equipment_revenue {
    type: number
    group_label: "Dynamic Measures"
    value_format: "$###,###.00"
    sql:
       case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${h_equipment_revenue_mtd}
        else ${h_equipment_revenue}
    end;;
  }

  measure: d_dpa_revenue {
    type: number
    group_label: "Dynamic Measures"
    value_format: "$###,###.00"
    sql:
       case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${h_dpa_revenue_mtd}
        else ${h_dpa_revenue}
    end;;
  }

  measure: d_other_revenue {
    type: number
    group_label: "Dynamic Measures"
    value_format: "$###,###.00"
    sql:
       case
        when {% parameter parameters_revops.metric_aggregation_level %} = 'MTD' then ${h_other_revenue_mtd}
        else ${h_other_revenue}
    end;;
  }

}
