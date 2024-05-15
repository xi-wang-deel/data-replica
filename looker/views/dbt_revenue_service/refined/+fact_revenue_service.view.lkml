include: "/looker/views/dbt_revenue_service/base/fact_revenue_service.view.lkml"

view: +fact_revenue_service {
  ############
  #---SETS---#
  ############

  #{
  #}

  #########################
  #---CUSTOM DIMENSIONS---#
  #########################

  #{

  dimension: is_integer_organization_id {
    type: yesno
    hidden: yes
    sql: is_integer(${organization_id}::variant) ;;
  }

  dimension: is_integer_contract_id {
    type: yesno
    hidden: yes
    sql: is_integer(${contract_id}::variant) ;;
  }

  dimension: is_integer_invoice_id {
    type: yesno
    hidden: yes
    sql: is_integer(${invoice_id}::variant) ;;
  }

  dimension: is_integer_team_id {
    type: yesno
    hidden: yes
    sql: is_integer(${team_id}::variant) ;;
  }

  dimension: is_integer_profile_id {
    type: yesno
    hidden: yes
    sql: is_integer(${profile_id}::variant) ;;
  }

  dimension: is_integer_transaction_id {
    type: yesno
    hidden: yes
    sql: is_integer(${transaction_id}::variant) ;;
  }

  #}

  #########################
  #--- CUSTOM MEASURES ---#
  #########################

  #{

  # organization_id
  measure: count_organization_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_organization_id},1,0) ;;
    value_format_name: decimal_0
    link: {
      label: "Revenue Service entries with Organization IDs"
      url: "{{ drill_fields_with_organization_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Organization IDs"
      url: "{{ drill_fields_without_organization_id._link }}"
    }
  }

  measure: pct_count_filled_organization_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(div0(${count_organization_id}, ${count}) * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Revenue Service entries with Organization IDs"
      url: "{{ drill_fields_with_organization_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Organization IDs"
      url: "{{ drill_fields_without_organization_id._link }}"
    }
  }

  measure: sum_revenue_usd_with_organization_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_organization_id},${revenue_in_usd},0) ;;
    value_format_name: usd_0
    link: {
      label: "Revenue Service entries with Organization IDs"
      url: "{{ drill_fields_with_organization_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Organization IDs"
      url: "{{ drill_fields_without_organization_id._link }}"
    }
  }

  measure: pct_revenue_usd_filled_organization_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(div0(${sum_revenue_usd_with_organization_id}, ${sum_revenue_in_usd}) * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Revenue Service entries with Organization IDs"
      url: "{{ drill_fields_with_organization_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Organization IDs"
      url: "{{ drill_fields_without_organization_id._link }}"
    }
  }



  # contract_id
  measure: count_contract_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_contract_id},1,0) ;;
    value_format_name: decimal_0
    link: {
      label: "Revenue Service entries with Contract IDs"
      url: "{{ drill_fields_with_contract_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Contract IDs"
      url: "{{ drill_fields_without_contract_id._link }}"
    }
  }

  measure: pct_count_filled_contract_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(${count_contract_id} / ${count} * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Revenue Service entries with Contract IDs"
      url: "{{ drill_fields_with_contract_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Contract IDs"
      url: "{{ drill_fields_without_contract_id._link }}"
    }
  }

  measure: sum_revenue_usd_with_contract_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_contract_id},${revenue_in_usd},0) ;;
    value_format_name: usd_0
    link: {
      label: "Revenue Service entries with Contract IDs"
      url: "{{ drill_fields_with_contract_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Contract IDs"
      url: "{{ drill_fields_without_contract_id._link }}"
    }
  }

  measure: pct_revenue_usd_filled_contract_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(div0(${sum_revenue_usd_with_contract_id}, ${sum_revenue_in_usd}) * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Revenue Service entries with Contract IDs"
      url: "{{ drill_fields_with_contract_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Contract IDs"
      url: "{{ drill_fields_without_contract_id._link }}"
    }
  }



  # invoice_id
  measure: count_invoice_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_invoice_id},1,0) ;;
    value_format_name: decimal_0
    link: {
      label: "Revenue Service entries with Invoice IDs"
      url: "{{ drill_fields_with_invoice_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Invoice IDs"
      url: "{{ drill_fields_without_invoice_id._link }}"
    }
  }

  measure: pct_count_filled_invoice_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(${count_invoice_id} / ${count} * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Revenue Service entries with Invoice IDs"
      url: "{{ drill_fields_with_invoice_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Invoice IDs"
      url: "{{ drill_fields_without_invoice_id._link }}"
    }
  }

  measure: sum_revenue_usd_with_invoice_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_invoice_id},${revenue_in_usd},0) ;;
    value_format_name: usd_0
    link: {
      label: "Revenue Service entries with Invoice IDs"
      url: "{{ drill_fields_with_invoice_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Invoice IDs"
      url: "{{ drill_fields_without_invoice_id._link }}"
    }
  }

  measure: pct_revenue_usd_filled_invoice_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(div0(${sum_revenue_usd_with_invoice_id}, ${sum_revenue_in_usd}) * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Revenue Service entries with Invoice IDs"
      url: "{{ drill_fields_with_invoice_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Invoice IDs"
      url: "{{ drill_fields_without_invoice_id._link }}"
    }
  }



  # team_id
  measure: count_team_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_team_id},1,0) ;;
    value_format_name: decimal_0
    link: {
      label: "Revenue Service entries with Team IDs"
      url: "{{ drill_fields_with_team_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Team IDs"
      url: "{{ drill_fields_without_team_id._link }}"
    }
  }

  measure: pct_count_filled_team_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(${count_team_id} / ${count} * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Revenue Service entries with Team IDs"
      url: "{{ drill_fields_with_team_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Team IDs"
      url: "{{ drill_fields_without_team_id._link }}"
    }
  }

  measure: sum_revenue_usd_with_team_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_team_id},${revenue_in_usd},0) ;;
    value_format_name: usd_0
    link: {
      label: "Revenue Service entries with Team IDs"
      url: "{{ drill_fields_with_team_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Team IDs"
      url: "{{ drill_fields_without_team_id._link }}"
    }
  }

  measure: pct_revenue_usd_filled_team_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(div0(${sum_revenue_usd_with_team_id}, ${sum_revenue_in_usd}) * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Revenue Service entries with Team IDs"
      url: "{{ drill_fields_with_team_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Team IDs"
      url: "{{ drill_fields_without_team_id._link }}"
    }
  }



  # profile_id
  measure: count_profile_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_profile_id},1,0) ;;
    value_format_name: decimal_0
    link: {
      label: "Revenue Service entries with Profile IDs"
      url: "{{ drill_fields_with_profile_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Profile IDs"
      url: "{{ drill_fields_without_profile_id._link }}"
    }
  }

  measure: pct_count_filled_profile_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(${count_profile_id} / ${count} * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Revenue Service entries with Profile IDs"
      url: "{{ drill_fields_with_profile_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Profile IDs"
      url: "{{ drill_fields_without_profile_id._link }}"
    }
  }

  measure: sum_revenue_usd_with_profile_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_profile_id},${revenue_in_usd},0) ;;
    value_format_name: usd_0
    link: {
      label: "Revenue Service entries with Profile IDs"
      url: "{{ drill_fields_with_profile_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Profile IDs"
      url: "{{ drill_fields_without_profile_id._link }}"
    }
  }

  measure: pct_revenue_usd_filled_profile_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(div0(${sum_revenue_usd_with_profile_id}, ${sum_revenue_in_usd}) * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Revenue Service entries with Profile IDs"
      url: "{{ drill_fields_with_profile_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Profile IDs"
      url: "{{ drill_fields_without_profile_id._link }}"
    }
  }



  # transaction_id
  measure: count_transaction_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_transaction_id},1,0) ;;
    value_format_name: decimal_0
    link: {
      label: "Revenue Service entries with Transaction IDs"
      url: "{{ drill_fields_with_transaction_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Transaction IDs"
      url: "{{ drill_fields_without_transaction_id._link }}"
    }
  }

  measure: pct_count_filled_transaction_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(${count_transaction_id} / ${count} * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Revenue Service entries with Transaction IDs"
      url: "{{ drill_fields_with_transaction_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Transaction IDs"
      url: "{{ drill_fields_without_transaction_id._link }}"
    }
  }

  measure: sum_revenue_usd_with_transaction_id {
    group_label: "Metadata Availability"
    type: sum
    sql: iff(${is_integer_transaction_id},${revenue_in_usd},0) ;;
    value_format_name: usd_0
    link: {
      label: "Revenue Service entries with Transaction IDs"
      url: "{{ drill_fields_with_transaction_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Transaction IDs"
      url: "{{ drill_fields_without_transaction_id._link }}"
    }
  }

  measure: pct_revenue_usd_filled_transaction_id {
    group_label: "Metadata Availability"
    type: number
    sql: floor(div0(${sum_revenue_usd_with_transaction_id}, ${sum_revenue_in_usd}) * 100)/100 ;;
    value_format_name: percent_0
    link: {
      label: "Revenue Service entries with Transaction IDs"
      url: "{{ drill_fields_with_transaction_id._link }}"
    }
    link: {
      label: "Revenue Service entries without Transaction IDs"
      url: "{{ drill_fields_without_transaction_id._link }}"
    }
  }

  #}

  ############################################
  #---DUMMY MEASURES - FOR DRILL DOWN SETS---#
  ############################################

  #{
  # organization_id
  measure: drill_fields_with_organization_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, organization_id]
    filters: [is_integer_organization_id: "yes"]
  }

  measure: drill_fields_without_organization_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, organization_id]
    filters: [is_integer_organization_id: "no"]
  }



  # contract_id
  measure: drill_fields_with_contract_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, contract_id]
    filters: [is_integer_contract_id: "yes"]
  }

  measure: drill_fields_without_contract_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, contract_id]
    filters: [is_integer_contract_id: "no"]
  }



  # invoice_id
  measure: drill_fields_with_invoice_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, invoice_id]
    filters: [is_integer_invoice_id: "yes"]
  }

  measure: drill_fields_without_invoice_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, invoice_id]
    filters: [is_integer_invoice_id: "no"]
  }



  # team_id
  measure: drill_fields_with_team_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, team_id]
    filters: [is_integer_team_id: "yes"]
  }

  measure: drill_fields_without_team_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, team_id]
    filters: [is_integer_team_id: "no"]
  }



  # profile_id
  measure: drill_fields_with_profile_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, profile_id]
    filters: [is_integer_profile_id: "yes"]
  }

  measure: drill_fields_without_profile_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, profile_id]
    filters: [is_integer_profile_id: "no"]
  }



  # transaction_id
  measure: drill_fields_with_transaction_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, transaction_id]
    filters: [is_integer_transaction_id: "yes"]
  }

  measure: drill_fields_without_transaction_id {
    hidden: yes
    type: sum
    sql: 0 ;;
    drill_fields: [detail*, transaction_id]
    filters: [is_integer_transaction_id: "no"]
  }

  #}

}
