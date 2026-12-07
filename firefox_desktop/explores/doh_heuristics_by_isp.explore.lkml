include: "/firefox_desktop/views/doh_heuristics_by_isp.view.lkml"

explore: doh_heuristics_by_isp {
  label: "DoH Heuristics by ISP"
  description: "Per country/ISP share of Firefox Desktop clients for which each DoH heuristic disabled DoH, over the last 7 complete days"
}
