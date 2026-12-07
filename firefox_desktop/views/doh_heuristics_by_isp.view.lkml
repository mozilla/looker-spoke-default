view: doh_heuristics_by_isp {
  derived_table: {
    sql:
      WITH ev AS (
        SELECT
          client_id,
          DATE(submission_timestamp) AS submission_date,
          metadata.geo.country AS country,
          metadata.isp.name AS isp,
          ARRAY_CONCAT(
            SPLIT(IFNULL(JSON_VALUE(event_extra, '$.canaries'), ''), ','),
            SPLIT(IFNULL(JSON_VALUE(event_extra, '$.filtering'), ''), ','),
            SPLIT(IFNULL(JSON_VALUE(event_extra, '$.enterprise'), ''), ','),
            SPLIT(IFNULL(JSON_VALUE(event_extra, '$.platform'), ''), ',')
          ) AS heuristics
        FROM
          `moz-fx-data-shared-prod.firefox_desktop_derived.events_stream_v1`
        WHERE
          DATE(submission_timestamp) BETWEEN DATE_SUB(CURRENT_DATE(), INTERVAL 7 DAY)
          AND DATE_SUB(CURRENT_DATE(), INTERVAL 1 DAY)
          AND event_category = 'doh'
          AND event_name = 'evaluate_v2_heuristics'
      ),
      isp_clients AS (
        SELECT country, isp, COUNT(DISTINCT client_id) AS clients
        FROM ev
        GROUP BY country, isp
      ),
      tripped AS (
        SELECT country, isp, heuristic, COUNT(DISTINCT client_id) AS tripped_clients
        FROM ev, UNNEST(heuristics) AS heuristic
        WHERE heuristic != ''
        GROUP BY country, isp, heuristic
      ),
      global_share AS (
        SELECT
          heuristic,
          COUNT(DISTINCT client_id) / (SELECT COUNT(DISTINCT client_id) FROM ev) AS global_share
        FROM ev, UNNEST(heuristics) AS heuristic
        WHERE heuristic != ''
        GROUP BY heuristic
      )
      SELECT
        tripped.heuristic,
        tripped.country,
        tripped.isp,
        isp_clients.clients,
        tripped.tripped_clients,
        global_share.global_share,
        (SELECT MIN(submission_date) FROM ev) AS window_start,
        (SELECT MAX(submission_date) FROM ev) AS window_end
      FROM tripped
      JOIN isp_clients USING (country, isp)
      JOIN global_share USING (heuristic)
    ;;
    sql_trigger_value: SELECT CURRENT_DATE() ;;
  }

  dimension: heuristic {
    description: "DoH heuristic that disabled DoH (doh.evaluate_v2_heuristics canaries/filtering/enterprise/platform extras)"
    type: string
    sql: ${TABLE}.heuristic ;;
  }

  dimension: country {
    description: "Country from GeoIP of the submitting IP"
    type: string
    map_layer_name: countries
    sql: ${TABLE}.country ;;
  }

  dimension: isp {
    label: "ISP"
    description: "ISP name from the MaxMind ISP lookup of the submitting IP (metadata.isp.name)"
    type: string
    sql: ${TABLE}.isp ;;
  }

  dimension: clients {
    description: "Distinct clients that ran DoH heuristics on this ISP in the window"
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.clients ;;
  }

  dimension: tripped_clients {
    description: "Distinct clients on this ISP for which this heuristic disabled DoH at least once in the window"
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.tripped_clients ;;
  }

  dimension: share {
    description: "tripped_clients / clients"
    type: number
    value_format_name: percent_1
    sql: SAFE_DIVIDE(${tripped_clients}, ${clients}) ;;
  }

  dimension: global_share {
    description: "Share of all clients for which this heuristic disabled DoH at least once in the window"
    type: number
    value_format_name: percent_2
    sql: ${TABLE}.global_share ;;
  }

  dimension: window_start {
    type: date
    datatype: date
    convert_tz: no
    sql: ${TABLE}.window_start ;;
  }

  dimension: window_end {
    type: date
    datatype: date
    convert_tz: no
    sql: ${TABLE}.window_end ;;
  }
}
