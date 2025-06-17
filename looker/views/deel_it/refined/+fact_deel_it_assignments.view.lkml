include: "../base/fact_deel_it_assignments.view.lkml"

view: +fact_deel_it_assignments {
  ## Owner: 'Alcan' ;;
  ## Created date: 20250617 ;;
  ## Updated date: 20250617 ;;
  ## Description: 'Extended fact_deel_it_assignments view' ;;

  ##################
  # ------SETS------#
  ##################

  #{

  #}

  ##################
  # ---PARAMETERS---#
  ##################

  #{
  # Add parameters as needed
  #}

  ##################
  # ---CUSTOM DIMENSIONS---#
  ##################

  #{
  dimension: assignment_details_link {
    label: "View Assignment Details in Hofy Admin"
    description: "A clickable link to the assignment details page in the Hofy admin app."
    type: string
    sql: ${TABLE}.id;;
    html: <a href="https://admin.app.hofy.com/assignments/delivery/assignment/{{ value }}/details" target="_blank">https://admin.app.hofy.com/assignments/delivery/assignment/{{ value }}/details</a> ;;
  }


  #}

  ##################
  # ----MEASURES----#
  ##################

  #{

  #}
}
