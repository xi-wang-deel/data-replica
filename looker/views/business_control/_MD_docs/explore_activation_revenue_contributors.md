---

navigation:
  - title: *Revenue Contributor Activations*
  - section: 1 - Introduction
  - section: 2 - Tables & Views
  - section: 3 - FAQs
  - section: 4 - Glossary
  - section: 5 - References
  - section: 6 - Contact Information
  - section: 7 - Feedback

---

<html>

<h1> <i><a href="https://deel.cloud.looker.com/explore/business_control/fact_activation_revenue_contributors" target="_blank"><img src="">Revenue Contributor Activations</a></i> - User Guide </h1>
<body>

<nav>
    <ul>
        <li><a href="#introduction">1 - Introduction</a></li>
        <li><a href="#explore-tables">2 - Tables & Views</a></li>
        <li><a href="#faqs">3 - Frequently Asked Questions (FAQs)</a></li>
        <li><a href="#glossary">4 - Glossary</a></li>
        <li><a href="#references">5 - References</a></li>
        <li><a href="#contact">6 - Contact Information</a></li>
        <li><a href="#feedback">7 - Feedback and Improvement</a></li>
    </ul>
</nav>



<h2 id="introduction">1 - Introduction:</h2>
<br><u><strong>Description:</strong></u> Monthly view on contract revenue streams and whether they are revenue generating, as well as activations and deactivations.
<br><u><strong>Use Case:</strong></u> Aggregating the number of revenue generating contracts by revenue stream (such as EOR), and accounting for month-over-month changes.
<br><u><strong>Business Owner:</strong></u>
<a href="https://letsdeel.slack.com/team/U02R599JJ1H" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>Pavan Vasisht</a>
<a href="https://letsdeel.slack.com/team/U04JW8DQJQM" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>Michael Badu</a>
<!--<br><u><strong>Project Manager:</strong></u> <a href="https://letsdeel.slack.com/team/*INSERT*" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>*INSERT*</a>-->
<br><u><strong>Data Owner:</strong></u> <a href="https://letsdeel.slack.com/team/U06BEF8GES2" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>Thomas Chan</a>



<h2 id="explore-tables">2 - Tables & Views:</h2>
<p><H4><u><strong>Main Table:</strong></u> Revenue Contributor Activations</H4>
<br><u><strong>Contribution Date:</strong></u> This is the month of analysis. An entry in this table does not guarantee that the contract and revenue stream is generating revenue. (see "Is Revenue Contributor" field).
<br><u><strong>Is Revenue Contributor:</strong></u> Did the specific contract and revenue stream generate revenue as of the contribution month?
<br><u><strong>Is Activated:</strong></u> The specific contract and revenue stream was considered activated as of the contribution month.
<br><u><strong>Is Deactivated:</strong></u> The specific contract and revenue stream was considered deactivated as of the contribution month.
</p>

<p><H4><u><strong>Joined Tables:</strong></u> Contracts and Revenue Streams</H4>
<br>
Contracts provide additional details on contract type, as well as dates such as created, effective, and completed at.
Revenue Streams provides details on the revenue category and revenue stream.
</p>
<p><H4><u><strong>Relevant Metrics:</strong></u></H4>
<br><u><strong>Count Revenue Contributors:</strong></u><br>
For a contribution month (or other timeframe), counts the Contract IDs by Revenue Stream ID where the contract is revenue generating. This will count the same contract ID multiple times if the contract has multiple revenue streams.

<br><u><strong>Count Distinct Revenue Contributors:</strong></u><br>
For a contribution month (or other timeframe), counts the distinct Contract IDs where the contract is revenue generating. This is useful to avoid double counting contracts when filtering for multiple revenue streams.

<br><u><strong>Count Distinct Activated:</strong></u><br>
For a contribution month (or other timeframe), counts the distinct Contract IDs where the contract was activated.

<br><u><strong>Count Distinct Deactivated:</strong></u><br>
For a contribution month (or other timeframe), counts the distinct Contract IDs where the contract was deactivated.

<br><u><strong>Diff Distinct Activated vs Deactivated:</strong></u><br>
For a contribution month (or other timeframe), provides the net amount of activated contracts (i.e. Count Distinct Activated - Count Distinct Deactivated)
</p>



<h2 id="faqs">3 - Frequently Asked Questions (FAQs):</h2>
<!--<p>- *INSERT*</p>-->
<!--<p>- *INSERT*</p>-->

<h2 id="glossary">4 - Glossary:</h2>
<!--<p>*INSERT*</p>-->
<!--<p> <a href="*MODEL_DICTIONARY_LINK*" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height=16 width=16>Data Dictionary</a> - Only for Users with Explore Access</p>-->


<h2 id="references">5 - References:</h2>
<!--<p> <a href="https://deel.cloud.looker.com/extensions/marketplace_extension_lookml_diagram::lookml-diagram/" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height=16 width=16>Looker Diagram</a> - Only for Users with Explore Access </p>-->
<p> <a href="https://dbt-docs.srd.deel.tools/#!/model/model.snowflake.fact_activation_revenue_contributors" target="_blank"><img src="https://avatars.githubusercontent.com/u/77229014?v=4" height=16 width=16>dbt Docs - Main Fact table</a> </p>


<h2 id="contact">6 - Contact Information:</h2>
<p> <a href="https://letsdeel.atlassian.net/servicedesk/customer/portal/41" target="_blank"><img
src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16>Data Team Service Desk</a> </p>
<a href="https://letsdeel.slack.com/archives/CMESHSQLV" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>#deel-data</a>

<h2 id="feedback">7 - Feedback and Improvement:</h2>
<p>We highly value your input and experience as users of our explore. Your feedback on the clarity and usefulness of this document is essential to us. By sharing your thoughts, you play a vital role in shaping the quality of our resources.</p>
<a href="https://letsdeel.slack.com/archives/CMESHSQLV" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>#deel-data</a>


</body>
</html>
