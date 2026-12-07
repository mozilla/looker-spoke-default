- dashboard: doh_heuristics_by_isp
  title: DoH Heuristics by ISP
  description: "Share of Firefox Desktop clients per country/ISP for which each DoH heuristic disabled DoH at least once in the last 7 complete days. ISP and country come from the IP that submitted the ping."
  layout: newspaper
  preferred_viewer: dashboards-next
  filters:
  - name: Country
    title: Country
    type: field_filter
    default_value: ''
    allow_multiple_values: true
    required: false
    ui_config:
      type: tag_list
      display: popover
    model: firefox_desktop
    explore: doh_heuristics_by_isp
    listens_to_filters: []
    field: doh_heuristics_by_isp.country
  - name: Min Clients
    title: Min Clients
    type: field_filter
    default_value: ">=20000"
    allow_multiple_values: true
    required: false
    ui_config:
      type: advanced
      display: popover
    model: firefox_desktop
    explore: doh_heuristics_by_isp
    listens_to_filters: []
    field: doh_heuristics_by_isp.clients
  elements:
  - title: Global Share by Heuristic
    name: Global Share by Heuristic
    model: firefox_desktop
    explore: doh_heuristics_by_isp
    type: looker_grid
    fields: [doh_heuristics_by_isp.heuristic, doh_heuristics_by_isp.global_share, doh_heuristics_by_isp.window_start, doh_heuristics_by_isp.window_end]
    sorts: [doh_heuristics_by_isp.global_share desc]
    limit: 50
    show_view_names: false
    row: 0
    col: 0
    width: 24
    height: 5
  - title: canary
    name: canary
    model: firefox_desktop
    explore: doh_heuristics_by_isp
    type: looker_grid
    fields: [doh_heuristics_by_isp.country, doh_heuristics_by_isp.isp, doh_heuristics_by_isp.clients, doh_heuristics_by_isp.tripped_clients, doh_heuristics_by_isp.share]
    filters:
      doh_heuristics_by_isp.heuristic: canary
    sorts: [doh_heuristics_by_isp.share desc]
    limit: 10
    show_view_names: false
    listen:
      Country: doh_heuristics_by_isp.country
      Min Clients: doh_heuristics_by_isp.clients
    row: 5
    col: 0
    width: 12
    height: 8
  - title: zscalerCanary
    name: zscalerCanary
    model: firefox_desktop
    explore: doh_heuristics_by_isp
    type: looker_grid
    fields: [doh_heuristics_by_isp.country, doh_heuristics_by_isp.isp, doh_heuristics_by_isp.clients, doh_heuristics_by_isp.tripped_clients, doh_heuristics_by_isp.share]
    filters:
      doh_heuristics_by_isp.heuristic: zscalerCanary
    sorts: [doh_heuristics_by_isp.share desc]
    limit: 10
    show_view_names: false
    listen:
      Country: doh_heuristics_by_isp.country
      Min Clients: doh_heuristics_by_isp.clients
    row: 5
    col: 12
    width: 12
    height: 8
  - title: google
    name: google
    model: firefox_desktop
    explore: doh_heuristics_by_isp
    type: looker_grid
    fields: [doh_heuristics_by_isp.country, doh_heuristics_by_isp.isp, doh_heuristics_by_isp.clients, doh_heuristics_by_isp.tripped_clients, doh_heuristics_by_isp.share]
    filters:
      doh_heuristics_by_isp.heuristic: google
    sorts: [doh_heuristics_by_isp.share desc]
    limit: 10
    show_view_names: false
    listen:
      Country: doh_heuristics_by_isp.country
      Min Clients: doh_heuristics_by_isp.clients
    row: 13
    col: 0
    width: 12
    height: 8
  - title: youtube
    name: youtube
    model: firefox_desktop
    explore: doh_heuristics_by_isp
    type: looker_grid
    fields: [doh_heuristics_by_isp.country, doh_heuristics_by_isp.isp, doh_heuristics_by_isp.clients, doh_heuristics_by_isp.tripped_clients, doh_heuristics_by_isp.share]
    filters:
      doh_heuristics_by_isp.heuristic: youtube
    sorts: [doh_heuristics_by_isp.share desc]
    limit: 10
    show_view_names: false
    listen:
      Country: doh_heuristics_by_isp.country
      Min Clients: doh_heuristics_by_isp.clients
    row: 13
    col: 12
    width: 12
    height: 8
  - title: browserParent
    name: browserParent
    model: firefox_desktop
    explore: doh_heuristics_by_isp
    type: looker_grid
    fields: [doh_heuristics_by_isp.country, doh_heuristics_by_isp.isp, doh_heuristics_by_isp.clients, doh_heuristics_by_isp.tripped_clients, doh_heuristics_by_isp.share]
    filters:
      doh_heuristics_by_isp.heuristic: browserParent
    sorts: [doh_heuristics_by_isp.share desc]
    limit: 10
    show_view_names: false
    listen:
      Country: doh_heuristics_by_isp.country
      Min Clients: doh_heuristics_by_isp.clients
    row: 21
    col: 0
    width: 12
    height: 8
  - title: policy
    name: policy
    model: firefox_desktop
    explore: doh_heuristics_by_isp
    type: looker_grid
    fields: [doh_heuristics_by_isp.country, doh_heuristics_by_isp.isp, doh_heuristics_by_isp.clients, doh_heuristics_by_isp.tripped_clients, doh_heuristics_by_isp.share]
    filters:
      doh_heuristics_by_isp.heuristic: policy
    sorts: [doh_heuristics_by_isp.share desc]
    limit: 10
    show_view_names: false
    listen:
      Country: doh_heuristics_by_isp.country
      Min Clients: doh_heuristics_by_isp.clients
    row: 21
    col: 12
    width: 12
    height: 8
  - title: modifiedRoots
    name: modifiedRoots
    model: firefox_desktop
    explore: doh_heuristics_by_isp
    type: looker_grid
    fields: [doh_heuristics_by_isp.country, doh_heuristics_by_isp.isp, doh_heuristics_by_isp.clients, doh_heuristics_by_isp.tripped_clients, doh_heuristics_by_isp.share]
    filters:
      doh_heuristics_by_isp.heuristic: modifiedRoots
    sorts: [doh_heuristics_by_isp.share desc]
    limit: 10
    show_view_names: false
    listen:
      Country: doh_heuristics_by_isp.country
      Min Clients: doh_heuristics_by_isp.clients
    row: 29
    col: 0
    width: 12
    height: 8
  - title: thirdPartyRoots
    name: thirdPartyRoots
    model: firefox_desktop
    explore: doh_heuristics_by_isp
    type: looker_grid
    fields: [doh_heuristics_by_isp.country, doh_heuristics_by_isp.isp, doh_heuristics_by_isp.clients, doh_heuristics_by_isp.tripped_clients, doh_heuristics_by_isp.share]
    filters:
      doh_heuristics_by_isp.heuristic: thirdPartyRoots
    sorts: [doh_heuristics_by_isp.share desc]
    limit: 10
    show_view_names: false
    listen:
      Country: doh_heuristics_by_isp.country
      Min Clients: doh_heuristics_by_isp.clients
    row: 29
    col: 12
    width: 12
    height: 8
  - title: vpn
    name: vpn
    model: firefox_desktop
    explore: doh_heuristics_by_isp
    type: looker_grid
    fields: [doh_heuristics_by_isp.country, doh_heuristics_by_isp.isp, doh_heuristics_by_isp.clients, doh_heuristics_by_isp.tripped_clients, doh_heuristics_by_isp.share]
    filters:
      doh_heuristics_by_isp.heuristic: vpn
    sorts: [doh_heuristics_by_isp.share desc]
    limit: 10
    show_view_names: false
    listen:
      Country: doh_heuristics_by_isp.country
      Min Clients: doh_heuristics_by_isp.clients
    row: 37
    col: 0
    width: 12
    height: 8
  - title: proxy
    name: proxy
    model: firefox_desktop
    explore: doh_heuristics_by_isp
    type: looker_grid
    fields: [doh_heuristics_by_isp.country, doh_heuristics_by_isp.isp, doh_heuristics_by_isp.clients, doh_heuristics_by_isp.tripped_clients, doh_heuristics_by_isp.share]
    filters:
      doh_heuristics_by_isp.heuristic: proxy
    sorts: [doh_heuristics_by_isp.share desc]
    limit: 10
    show_view_names: false
    listen:
      Country: doh_heuristics_by_isp.country
      Min Clients: doh_heuristics_by_isp.clients
    row: 37
    col: 12
    width: 12
    height: 8
  - title: nrpt
    name: nrpt
    model: firefox_desktop
    explore: doh_heuristics_by_isp
    type: looker_grid
    fields: [doh_heuristics_by_isp.country, doh_heuristics_by_isp.isp, doh_heuristics_by_isp.clients, doh_heuristics_by_isp.tripped_clients, doh_heuristics_by_isp.share]
    filters:
      doh_heuristics_by_isp.heuristic: nrpt
    sorts: [doh_heuristics_by_isp.share desc]
    limit: 10
    show_view_names: false
    listen:
      Country: doh_heuristics_by_isp.country
      Min Clients: doh_heuristics_by_isp.clients
    row: 45
    col: 0
    width: 12
    height: 8
  - title: privateDns
    name: privateDns
    model: firefox_desktop
    explore: doh_heuristics_by_isp
    type: looker_grid
    fields: [doh_heuristics_by_isp.country, doh_heuristics_by_isp.isp, doh_heuristics_by_isp.clients, doh_heuristics_by_isp.tripped_clients, doh_heuristics_by_isp.share]
    filters:
      doh_heuristics_by_isp.heuristic: privateDns
    sorts: [doh_heuristics_by_isp.share desc]
    limit: 10
    show_view_names: false
    listen:
      Country: doh_heuristics_by_isp.country
      Min Clients: doh_heuristics_by_isp.clients
    row: 45
    col: 12
    width: 12
    height: 8
