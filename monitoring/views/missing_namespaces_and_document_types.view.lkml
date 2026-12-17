view: missing_namespaces_and_document_types {
  derived_table: {
    sql: WITH error_counts AS (
      SELECT
        DATE(submission_timestamp) AS submission_date,
        document_namespace,
        document_type,
        document_version,
        error_type,
        COUNT(*) AS error_count
      FROM
        mozdata.monitoring.payload_bytes_error_structured
      WHERE
        -- 14 full days, so the last-week and previous-week measures both cover whole days.
        submission_timestamp >= TIMESTAMP(DATE_SUB(CURRENT_DATE(), INTERVAL 14 DAY))
        AND exception_class = 'com.mozilla.telemetry.ingestion.core.schema.SchemaNotFoundException'
      GROUP BY
        submission_date,
        document_namespace,
        document_type,
        document_version,
        error_type
    ),
    structured_daily_errors AS (
      SELECT
        submission_date,
        document_namespace,
        document_type,
        document_version,
        error_type,
        COALESCE(error_counts.error_count, 0) AS error_count
      FROM
        error_counts
    ),
    daily AS (
      SELECT
        document_namespace,
        submission_date,
        document_type,
        document_version,
        SUM(error_count) as total_errors,
        null AS total_pings
      FROM
        structured_daily_errors
      GROUP BY
        document_namespace,
        submission_date,
        document_type,
        document_version
      HAVING
        SUM(error_count) > 20
        AND NOT REGEXP_CONTAINS(document_namespace, '^org-mozilla-firefo.$')
        -- see https://bugzilla.mozilla.org/show_bug.cgi?id=1864571
        AND document_namespace != 'accounts-frontend-dev'
    ),
    -- Namespace-level values for the last 7 full days, repeated on each row, so a tile with
    -- one row per document type can still filter and file bugs per namespace.
    namespace_last_week AS (
      SELECT
        document_namespace,
        SUM(total_errors) AS namespace_errors_last_week,
        STRING_AGG(DISTINCT document_type, ', ' ORDER BY document_type) AS namespace_document_types
      FROM
        daily
      WHERE
        submission_date >= DATE_SUB(CURRENT_DATE(), INTERVAL 7 DAY)
        AND submission_date < CURRENT_DATE()
      GROUP BY
        document_namespace
    )
    SELECT
      daily.*,
      namespace_last_week.namespace_errors_last_week,
      namespace_last_week.namespace_document_types
    FROM
      daily
    LEFT JOIN
      namespace_last_week
    USING
      (document_namespace)
    ;;
  }

  # Dimensions
  dimension_group: submission {
    sql: ${TABLE}.submission_date ;;
    type: time
    timeframes: [
      raw,
      date
    ]
    convert_tz: no
    datatype: date
  }

  dimension: document_namespace {
    type: string
    sql: ${TABLE}.document_namespace ;;
  }

  dimension: document_type  {
    type: string
    sql:  ${TABLE}.document_type ;;
  }

  dimension: document_version  {
    type: string
    sql:  ${TABLE}.document_version ;;
  }

  dimension: namespace_errors_last_week {
    label: "Namespace Errors (last 7 days)"
    description: "Errors for the whole namespace in the last 7 full days, across all its document types. Repeated on each row of the namespace."
    type: number
    sql: ${TABLE}.namespace_errors_last_week ;;
  }

  dimension: namespace_document_types {
    label: "Namespace Document Types (last 7 days)"
    description: "All missing document types of the namespace in the last 7 full days. Repeated on each row of the namespace."
    type: string
    sql: ${TABLE}.namespace_document_types ;;
  }

  # Files one bug per namespace, listing all its missing document types.
  # The tile must include namespace_errors_last_week and namespace_document_types.
  dimension: new_bug {
    label: "New Bug"
    type: string
    sql: "create Bug" ;;
    link: {
      label: "create new Bug"
      url: "
https://bugzilla.mozilla.org/enter_bug.cgi?
product=Data+Platform+and+Tools
&component=General
&bug_type=defect
&status_whiteboard=%5Bdataquality%5D
&short_desc=missing+namespaces+and+document+types+in+%60{{ document_namespace }}%60%3A%20 {{ namespace_document_types._value }}
&comment=`{{ document_namespace }}` had {{ namespace_errors_last_week._value }} pings with missing schemas in the past week. Document types: {{ namespace_document_types._value }}%0D%0A%0D%0A
See runbook for resolution details: {{ 'https://mozilla-hub.atlassian.net/wiki/spaces/IP/pages/284721153/Missing+Document+Namespace+Bugs' | url_encode }}
"
      icon_url: "https://bugzilla.mozilla.org/favicon.ico"
    }
  }

  # Used by the current "Missing document namespaces" and "Missing DocTypes/versions" tiles.
  # Remove both once dashboard 387 uses the combined tile with new_bug.
  dimension: new_bug_namespace_only {
    label: "New Bug Namespace"
    type: string
    sql: "create Bug" ;;
    link: {
      label: "create new Bug"
      url: "
https://bugzilla.mozilla.org/enter_bug.cgi?
product=Data+Platform+and+Tools
&component=General
&bug_type=defect
&status_whiteboard=%5Bdataquality%5D
&short_desc=missing+namespaces+and+document+types+in+%60{{ document_namespace }}%60%3A%20 {{ list_of_document_types._rendered_value }}
&comment=`{{ document_namespace }}` had {{ total_errors }} pings with missing schemas in the past week. Document types: {{ list_of_document_types._rendered_value }}%0D%0A%0D%0A
See runbook for resolution details: {{ 'https://mozilla-hub.atlassian.net/wiki/spaces/IP/pages/284721153/Missing+Document+Namespace+Bugs' | url_encode }}
"
      icon_url: "https://bugzilla.mozilla.org/favicon.ico"
    }
  }

  dimension: new_bug_namespace_and_type{
    label: "New Bug Namespace and Type"
    type: string
    sql: "create Bug" ;;
    link: {
      label: "create new Bug"
      url: "
https://bugzilla.mozilla.org/enter_bug.cgi?
product=Data+Platform+and+Tools
&component=General
&bug_type=defect
&status_whiteboard=%5Bdataquality%5D
&short_desc=missing+namespace+and+document+types+in+
{{ document_namespace }}.{{ document_type }}
&comment=`{{ document_namespace }}.{{ document_type }}` had {{ total_errors }} pings with missing schemas in the past week.%0D%0A%0D%0A
See runbook for resolution details: {{ 'https://mozilla-hub.atlassian.net/wiki/spaces/IP/pages/284721153/Missing+Document+Namespace+Bugs' | url_encode }}
"
      icon_url: "https://bugzilla.mozilla.org/favicon.ico"
    }
  }

  # Measures
  measure: total_pings {
    type: sum
    sql: ${TABLE}.total_pings ;;
  }
  measure: total_errors {
    type: sum
    sql: ${TABLE}.total_errors ;;
  }

  measure: total_errors_last_week {
    label: "Total Errors (last 7 days)"
    type: sum
    sql: ${TABLE}.total_errors ;;
    filters: [submission_date: "7 days ago for 7 days"]
  }

  measure: total_errors_prev_week {
    label: "Total Errors (2 weeks ago)"
    type: sum
    sql: ${TABLE}.total_errors ;;
    filters: [submission_date: "14 days ago for 7 days"]
  }

  measure: percent_change {
    label: "Diff % to two weeks ago"
    type: number
    sql: (${total_errors_last_week} - ${total_errors_prev_week}) / NULLIF(${total_errors_prev_week}, 0) ;;
    value_format_name: percent_2
  }
  measure: list_of_document_types {
    type: list
    list_field: document_type
  }
}
