# Impact Analysis Macro

This document provides context to our Impact Analysis Macro. Below you can find details about how the Macro operates, as well as information about how this Macro is added to our CI/CD workflow.

## Intro

In the context of our analytics workflow, it is crucial to ensure the consistency and accuracy of data between our production environment and local development environments. To facilitate this, we have introduced an Impact Analysis Macro in dbt, which runs for key models during our CI/CD process. 

This automated process offers several advantages to the quality control (QC) workflow. It eliminates the need for a manual step in the QC process, streamlining and expediting the verification of changes introduced through pull requests. Additionally, the workflow automatically flags differences in data, providing a proactive means of identifying potential issues that might be overlooked through manual inspection.

## Technical Context

We have standardized this Macro to utilize 3 different helper macros and output a fixed log. This means that we can add additional target by specifying different arguments for the object. If you have an idea for adding a new target table, please reach out to the `data-platform` team.

Demo Video 🎦: [Impact Analysis Macro Demo Video](https://drive.google.com/file/d/1JOcHGSrvf9qoQNRHa0wfnQOk-IQN5Nib/view?usp=sharing)

### Helper Macros

* **Date_comparison** - provide a date field, date granularity, aggregation type, and field to aggregate. Output will group by the date field and compare the aggregated values between both environments. 
* **Dimension_comparison** - provide a dimension, an aggregation type, and a field to aggregate. Outputs the aggregate field grouped by the dimension, and compares the value for both environments. 
* **Attribution_comparison** - provide an array of column names to compare the percentage of records where the columns are not NULL.

### Output Logs

<details>
<summary> After running the macro, we print logs that show the three different types of comparisons. The output of the final log would appear as seen below. </summary><p></p>

Here is an example for a **revenue comparison** in which we remove all EOR Revenue for testing purposes. 
* You can see below that we receive a `Warning` that there is a change in revenue sums across monthly grouping and grouping by revenue stream.

![Screenshot 2024-01-25 at 9 31 55 AM](https://github.com/letsdeel/data/assets/102390158/7563a697-6865-445b-bba0-892d134e8fad)

![Screenshot 2023-11-14 at 7 44 16 PM](https://github.com/letsdeel/data/assets/102390158/551c54b1-8f6b-4f58-b621-ed83796b8a41)
</details>

## CI/CD Implementation

<details>
<summary> We have added steps to our PR workflow to enable an automated data quality check between the modified code in a pull request (PR) and the production database. These data quality checks will occur on key data models (<code>revenue</code>, <code>attribution</code>, and <code>contracts</code>). </summary><p></p>

The new workflow steps consists of 2 functions:
1. `get-targets`, operates within the dbt directory. It examines the list of changed SQL files in the PR and matches them against predefined pairs of phrases and corresponding keywords. 
   1. If a match is found, the associated keyword is added to an array. 
   2. This array is then stored as an environment variable named targets. 
2. `run-impact-analysis`, runs only if targets are available. It operates in the dbt directory, using the dbt run-operation impact_analysis command for each target in the targets array. 
   1. The targets are specified with corresponding pull request information.

The workflow aims to automate the execution of impact analysis based on changes in specified SQL files within a GitHub PR. It focuses on specific data models associated with identified phrases, providing a streamlined process for running targeted analyses in response to pull requests affecting relevant files.

</details>


## Notes

### Running on a Local Database

<details>
<summary> In order to both, run this locally and execute on the PR build process, we include an <b>optional</b> argument <code>pr_number</code> to have this dynamic functionality. 
 </summary><p></p>

* If the user provides a PR database number, then we will utilize this value to create a PR DB string through concatenation.
* If the user does not provide a PR #, then we will simply compare production against your local environment.
</details>

### Adding a New Target

<details>
<summary> We have set up the macro so that adding a new target is relatively easy. For us to do so, we simply need to know what table to query and how we should query it. </summary><p></p>

1. **What is the production table that needs to be referenced?** 
   1. Example: `('analytics', 'dbt_revenue', 'fact_revenues')`
2. **What columns should we aggregate and compare monthly?**
   1. Example: `('revenue_date', 'month', 'sum', 'revenue_in_usd')`
3. **What dimensions should we aggregate by and compare?**
   1. Example: `('revenue_stream_id', 'sum', 'revenue_in_usd')`
4. **What columns should we measure attribution (%) over?** 
   1. Example: `('organization_id', 'contract_id', 'account_owner_id')`

</details>
