# stg_looker_api_deel__dashboards_elements


{% docs stg_looker_api_deel__dashboard_elements__dashboard_element_id %}
The unique ID of the dashboard element.
{% enddocs %}

{% docs stg_looker_api_deel__dashboard_elements__dashboard_id %}
The ID of the dashboard to which the element belongs.
{% enddocs %}

{% docs stg_looker_api_deel__dashboard_elements__look_id %}
The ID of the Look associated with the dashboard element.
{% enddocs %}

{% docs stg_looker_api_deel__dashboard_elements__result_maker_id %}
The ID of the result maker associated with the dashboard element.
{% enddocs %}

{% docs stg_looker_api_deel__dashboard_elements__result_maker_merge_result_id %}
The ID of the merge result for the result maker.
{% enddocs %}

{% docs stg_looker_api_deel__dashboard_elements__result_maker_query_id %}
The ID of the query for the result maker.
{% enddocs %}

{% docs stg_looker_api_deel__dashboard_elements__element_model %}
This column represents the model used in the Looker dashboard element. It indicates the LookML model from which the element's data is sourced. The model defines the structure and relationships of the data, including dimensions and measures.
{% enddocs %}

{% docs stg_looker_api_deel__dashboard_elements__element_explore %}
This column represents the explore associated with the Looker dashboard element. An explore in Looker provides a starting point for querying data, often corresponding to a primary view or a set of joined views in the LookML model.
{% enddocs %}

{% docs stg_looker_api_deel__dashboard_elements__slug %}
This column contains the slug for the Looker dashboard element. A slug is a URL-friendly string that uniquely identifies the dashboard element, making it easy to reference and share specific elements within Looker.
{% enddocs %}

{% docs stg_looker_api_deel__dashboard_elements__element_url %}
This column contains the URL of the Looker dashboard element. It provides a direct link to the element within Looker, allowing users to navigate to the specific visualization or dashboard component.
{% enddocs %}

{% docs stg_looker_api_deel__dashboard_elements__element_fields %}
This column lists the fields included in the Looker dashboard element. It encompasses dimensions, measures, and any other data fields used in the element's visualizations. These fields are defined in the LookML model and are used to build queries and visualizations.
{% enddocs %}

{% docs stg_looker_api_deel__dashboard_elements__element_filters %}
This column represents the filters applied to the Looker dashboard element. Filters limit the data displayed in the visualization based on specific criteria, helping users to focus on relevant subsets of data.
{% enddocs %}

{% docs stg_looker_api_deel__dashboard_elements__element_pivots %}
This column lists any pivoted fields in the Looker dashboard element. Pivoting allows users to reorganize data, typically by converting unique values from one column into multiple columns, which can be useful for comparison and analysis.
{% enddocs %}