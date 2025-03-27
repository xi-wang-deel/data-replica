include: "../base/fact_deel_it_new_user_equip_rate.view.lkml"

view: +fact_deel_it_new_user_equip_rate  {
  ## Owner: 'Alcan' ;;
  ## Created date: 20250225 ;;
  ## Updated date: 20250325 ;;
  ## Description: 'Extended fact_deel_it_new_user_equip_rate view for OKrs' ;;

  ##################
  # ------SETS------#
  ##################

  #{

  #}

  ##################
  # ---PARAMETERS---#
  ##################

  #{

  #}

  ##################
  # ---DIMENSIONS---#
  ##################

  #{

  #}

  ##################
  # ----MEASURES----#
  ##################

  #{

  measure: count_employees {
    label: "Count Employees"
    type: count_distinct
    sql: ${employee_id};;
    description: "Count the number of employees. This is the denominator for the OKR."
  }

  measure: count_laptops {
    label: "Count Laptops"
    type: count_distinct
    sql: ${laptop_user_id};;
    description: "Count the number of laptops. This is the numerator for the OKR."
  }

  measure: new_user_equip_rate {
    label: "New User Equip Rate/ Device Penetration Rate"
    type: number
    sql: ${count_laptops}/ NULLIF(${count_employees}, 0);;
    value_format: "0.00"
    description: "The ratio of users equipped"

  }

  #}
}
