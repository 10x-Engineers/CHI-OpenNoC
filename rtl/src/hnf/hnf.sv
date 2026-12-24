/*
* Copyright (c) 2024 Beijing Institute of Open Source Chip
* OpenNoC is licensed under Mulan PSL v2.
* You can use this software according to the terms and conditions of the Mulan PSL v2.
* You may obtain a copy of Mulan PSL v2 at:
*          http://license.coscl.org.cn/MulanPSL2
* THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
* EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
* MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
* See the Mulan PSL v2 for more details.
*
* Author:
*    Jianxing Wang <wangjianxing@bosc.ac.cn>
*    Jianhong Zhang <zhangjianhong@bosc.ac.cn>
*/

`include "hnf_defines.svh"
`include "hnf_param.svh"
`include "param_check.svh"

module hnf `HNF_PARAM
    (
    //inputs
    input  wire                                     CLK,
    input  wire                                     RST,

    //CHIE link activation
    output wire                                     TXLINKACTIVEREQ,
    input  wire                                     TXLINKACTIVEACK,
    input  wire                                     RXLINKACTIVEREQ,
    output wire                                     RXLINKACTIVEACK,
    // Chapter 15 (p.15-466): the system coherency interface. Sec 15.1 (p.15-466)
    // Figure 15-1 runs the pair between EACH Requester and the interconnect, so a
    // Home serving RNF_NID_LIST_PARAM takes one bit per entry, in that bit order.
    input  wire [HNF_MSHR_RNF_NUM_PARAM-1:0]        SYSCOREQ,
    output wire [HNF_MSHR_RNF_NUM_PARAM-1:0]        SYSCOACK,
    // A Snoop another node sent to that Requester is unanswered, e.g. the MN's
    // SYSCO_SNP_PEND; tie LOW where no other node snoops it.
    input  wire [HNF_MSHR_RNF_NUM_PARAM-1:0]        SYSCO_SNP_PEND,
    // SS16.2 (p.16-474): the broadcast pins of this Home's Subordinate interface, stable
    // out of reset. That interface is Non-snoopable throughout, so these two alone decide
    // which CMOs and Combined Writes it issues (SS16.2.2, SS16.2.3 p.16-475).
    input  wire                                     BROADCASTCACHEMAINTENANCE,
    input  wire                                     BROADCASTPERSIST,
    // SS16.2.4 (p.16-476): with BROADCASTATOMIC asserted this Home may pass an Atomic on.
    input  wire                                     BROADCASTATOMIC,
    output wire                                     TXSACTIVE,
    input  wire                                     RXSACTIVE,
    input  wire                                     RXREQFLITV,
    input  chie_pkg::req_flit_s                     RXREQFLIT,
    input  wire                                     RXREQFLITPEND,
    input  wire                                     RXRSPFLITV,
    input  chie_pkg::rsp_flit_s                     RXRSPFLIT,
    input  wire                                     RXRSPFLITPEND,
    input  wire                                     RXDATFLITV,
    input  chie_pkg::dat_flit_s                     RXDATFLIT,
    input  wire                                     RXDATFLITPEND,
    input  wire                                     TXREQLCRDV,
    input  wire                                     TXRSPLCRDV,
    input  wire                                     TXSNPLCRDV,
    input  wire                                     TXDATLCRDV,

    //outputs
    output wire                                     RXREQLCRDV,
    output wire                                     RXRSPLCRDV,
    output wire                                     RXDATLCRDV,
    output wire                                     TXREQFLITV,
    output chie_pkg::req_flit_s                     TXREQFLIT,
    output wire                                     TXREQFLITPEND,
    output wire                                     TXRSPFLITV,
    output chie_pkg::rsp_flit_s                     TXRSPFLIT,
    output wire                                     TXRSPFLITPEND,
    output wire                                     TXSNPFLITV,
    output opennoc_hnf_pkg::snp_routed_s            TXSNPFLIT,
    output wire                                     TXSNPFLITPEND,
    output wire                                     TXDATFLITV,
    output chie_pkg::dat_flit_s                     TXDATFLIT,
    output wire                                     TXDATFLITPEND,
    output wire [2:0]                               notify_reg,

    // SS4.3 (p.4-192): "Home can send a SnpQuery snoop without any corresponding
    // request". With HNF_SNPQUERY_EN_PARAM set, SNPQ_REQ_* names the line and the
    // RNF_NID_LIST_PARAM entry to query; SNPQ_RSP_* reports the Snoopee's precise
    // state, or SENT=0 where that interface is outside the coherency domain.
    input  wire                                     SNPQ_REQ_VALID,
    output wire                                     SNPQ_REQ_READY,
    input  wire [CHIE_REQ_ADDR_WIDTH_PARAM-1:0]     SNPQ_REQ_ADDR,
    input  wire                                     SNPQ_REQ_NS,
    input  wire [`RNF_WIDTH-1:0]                    SNPQ_REQ_RN,
    output wire                                     SNPQ_RSP_VALID,
    output wire                                     SNPQ_RSP_SENT,
    output chie_pkg::resp_state_e                   SNPQ_RSP_RESP,
    output chie_pkg::resp_err_e                     SNPQ_RSP_RESPERR

`ifdef tb_hnf
    ,
    //debug ports
    //inputs
    input  wire                                     dbg_l3_valid_q,
    input  wire [`LOC_INDEX_WIDTH-1:0]              dbg_l3_index_q,
    input  wire [`LOC_WAY_NUM-1:0]                  dbg_l3_rd_ways_q,
    input  wire [`CACHE_LINE_WIDTH-1:0]             dbg_l3_wr_data_q,
    input  wire [`LOC_WAY_NUM-1:0]                  dbg_l3_wr_ways_q,
    input  wire                                     dbg_loc_valid_q,
    input  wire [`LOC_INDEX_WIDTH-1:0]              dbg_loc_index_q,
    input  wire                                     dbg_loc_rd_en_q,
    input  wire [`LOC_WAY_NUM-1:0]                  dbg_loc_wr_ways_q,
    input  wire [`LOC_CLINE_WIDTH-1:0]              dbg_loc_wr_cline_q,
    input  wire                                     dbg_sf_valid_q,
    input  wire [`SF_INDEX_WIDTH-1:0]               dbg_sf_index_q,
    input  wire                                     dbg_sf_rd_en_q,
    input  wire [`SF_WAY_NUM-1:0]                   dbg_sf_wr_ways_q,
    input  wire [`SF_CLINE_WIDTH-1:0]               dbg_sf_wr_cline_q,
    input  wire                                     dbg_lru_valid_q,
    input  wire [`LOC_INDEX_WIDTH-1:0]              dbg_lru_index_q,
    input  wire                                     dbg_lru_rd_en_q,
    input  wire                                     dbg_lru_wr_en_q,
    input  wire [`LRU_CLINE_WIDTH-1:0]              dbg_lru_wr_data_q,

    //outputs
    output wire [`CACHE_LINE_WIDTH-1:0]             dbg_l3_rd_data_q,
    output wire [`LRU_CLINE_WIDTH-1:0]              dbg_lru_rd_data_q,
    output wire [`LOC_CLINE_WIDTH*`LOC_WAY_NUM-1:0] dbg_loc_rd_clines_q,
    output wire [`SF_CLINE_WIDTH*`SF_WAY_NUM-1:0]   dbg_sf_rd_clines_q
`endif
    );

    //wires
    wire                                     biq_req_valid_s0_q;
    wire [chie_pkg::REQ_ADDR_WIDTH-1:0]      biq_req_addr_s0_q;
    wire                                     li_mshr_rxreq_snpq_s0;
    wire                                     snpq_req_valid_s0;

    assign snpq_req_valid_s0 = SNPQ_REQ_VALID & (HNF_SNPQUERY_EN_PARAM != 0);
    wire                                     qos_seq_pool_full_s0_q;
    wire                                     rxreq_retry_enable_s0;
    wire                                     mshr_txreq_bypass_valid_s1;
    wire [3:0]                               mshr_txreq_bypass_qos_s1;
    wire [11:0]                              mshr_txreq_bypass_txnid_s1;
    wire [chie_pkg::NID_WIDTH-1:0]           mshr_txreq_bypass_returnnid_s1;
    wire [12-1:0]                            mshr_txreq_bypass_returntxnid_s1;
    chie_pkg::req_opcode_e                   mshr_txreq_bypass_opcode_s1;
    wire [1:0]                               mshr_txreq_bypass_tagop_s1;
    wire [7:0]                               mshr_txreq_bypass_taggroupid_s1;
    chie_pkg::size_e                         mshr_txreq_bypass_size_s1;
    wire [chie_pkg::REQ_ADDR_WIDTH-1:0]      mshr_txreq_bypass_addr_s1;
    wire                                     mshr_txreq_bypass_ns_s1;
    wire                                     mshr_txreq_bypass_allowretry_s1;
    chie_pkg::order_e                        mshr_txreq_bypass_order_s1;
    wire [3:0]                               mshr_txreq_bypass_pcrdtype_s1;
    chie_pkg::memattr_s                      mshr_txreq_bypass_memattr_s1;
    wire                                     mshr_txreq_bypass_dodwt_s1;
    wire                                     mshr_txreq_bypass_tracetag_s1;
    chie_pkg::mpam_s                         mshr_txreq_bypass_mpam_s1;
    chie_pkg::req_rsvdc_t                    mshr_txreq_bypass_rsvdc_s1;
    wire                                     mshr_txreq_valid_sx1_q;
    wire [3:0]                               mshr_txreq_qos_sx1;
    wire [11:0]                              mshr_txreq_txnid_sx1_q;
    wire [chie_pkg::NID_WIDTH-1:0]           mshr_txreq_returnnid_sx1;
    wire [12-1:0]                            mshr_txreq_returntxnid_sx1;
    chie_pkg::req_opcode_e                   mshr_txreq_opcode_sx1;
    wire [1:0]                               mshr_txreq_tagop_sx1;
    wire [7:0]                               mshr_txreq_taggroupid_sx1;
    chie_pkg::size_e                         mshr_txreq_size_sx1;
    wire [chie_pkg::REQ_ADDR_WIDTH-1:0]      mshr_txreq_addr_sx1;
    wire                                     mshr_txreq_ns_sx1;
    wire                                     mshr_txreq_allowretry_sx1;
    chie_pkg::order_e                        mshr_txreq_order_sx1;
    wire [3:0]                               mshr_txreq_pcrdtype_sx1;
    chie_pkg::memattr_s                      mshr_txreq_memattr_sx1;
    wire                                     mshr_txreq_dodwt_sx1;
    wire                                     mshr_txreq_tracetag_sx1;
    wire                                     mshr_txreq_endian_sx1  ;
    chie_pkg::mpam_s                         mshr_txreq_mpam_sx1;
    chie_pkg::req_rsvdc_t                    mshr_txreq_rsvdc_sx1;
    wire                                     mshr_txrsp_bypass_valid_s1;
    wire [3:0]                               mshr_txrsp_bypass_qos_s1;
    wire [chie_pkg::NID_WIDTH-1:0]           mshr_txrsp_bypass_tgtid_s1;
    wire [11:0]                              mshr_txrsp_bypass_txnid_s1;
    chie_pkg::rsp_opcode_e                   mshr_txrsp_bypass_opcode_s1;
    chie_pkg::resp_err_e                     mshr_txrsp_bypass_resperr_s1;
    wire [11:0]                              mshr_txrsp_bypass_dbid_s1;
    wire                                     mshr_txrsp_bypass_tracetag_s1;
    wire                                     qos_txrsp_retryack_valid_s1;
    wire [3:0]                               qos_txrsp_retryack_qos_s1;
    wire [chie_pkg::NID_WIDTH-1:0]           qos_txrsp_retryack_tgtid_s1;
    wire [11:0]                              qos_txrsp_retryack_txnid_s1;
    wire [3:0]                               qos_txrsp_retryack_pcrdtype_s1;
    wire                                     qos_txrsp_retryack_tracetag_s1;
    wire                                     qos_txrsp_pcrdgnt_valid_s2;
    wire [3:0]                               qos_txrsp_pcrdgnt_qos_s2;
    wire [chie_pkg::NID_WIDTH-1:0]           qos_txrsp_pcrdgnt_tgtid_s2;
    wire [3:0]                               qos_txrsp_pcrdgnt_pcrdtype_s2;
    wire                                     mshr_txrsp_valid_sx1_q;
    wire [3:0]                               mshr_txrsp_qos_sx1;
    wire [chie_pkg::NID_WIDTH-1:0]           mshr_txrsp_tgtid_sx1;
    wire [11:0]                              mshr_txrsp_txnid_sx1_q;
    chie_pkg::rsp_opcode_e                   mshr_txrsp_opcode_sx1;
    chie_pkg::resp_err_e                     mshr_txrsp_resperr_sx1;
    chie_pkg::resp_state_e                   mshr_txrsp_resp_sx1;
    wire [11:0]                              mshr_txrsp_dbid_sx1;
    wire                                     mshr_txrsp_tracetag_sx1;
    wire                                     mshr_txsnp_valid_sx1_q;
    wire [3:0]                               mshr_txsnp_qos_sx1;
    wire [11:0]                              mshr_txsnp_txnid_sx1_q;
    wire [chie_pkg::NID_WIDTH-1:0]           mshr_txsnp_fwdnid_sx1;
    wire [11:0]                              mshr_txsnp_fwdtxnid_sx1;
    chie_pkg::snp_opcode_e                   mshr_txsnp_opcode_sx1;
    wire [chie_pkg::SNP_ADDR_WIDTH-1:0]      mshr_txsnp_addr_sx1;
    wire                                     mshr_txsnp_ns_sx1;
    wire                                     mshr_txsnp_rettosrc_sx1;
    wire                                     mshr_txsnp_tracetag_sx1;
    chie_pkg::mpam_s                         mshr_txsnp_mpam_sx1;
    wire [HNF_MSHR_RNF_NUM_PARAM-1:0]        mshr_txsnp_rn_vec_sx1;
    wire [HNF_MSHR_RNF_NUM_PARAM-1:0]        mshr_txsnp_stash_vec_sx1;
    chie_pkg::snp_opcode_e                   mshr_txsnp_stash_opcode_sx1;
    wire [5:0]                               mshr_txsnp_stash_lpid_sx1;
    wire [chie_pkg::NID_WIDTH-1:0]           mshr_txdat_tgtid_sx2;
    wire [11:0]                              mshr_txdat_txnid_sx2;
    chie_pkg::dat_opcode_e                   mshr_txdat_opcode_sx2;
    chie_pkg::resp_state_e                   mshr_txdat_resp_sx2;
    chie_pkg::resp_err_e                     mshr_txdat_resperr_sx2;
    wire [11:0]                              mshr_txdat_dbid_sx2;
    wire [1:0]                               mshr_txdat_ccid_sx2;
    wire                                     mshr_txdat_tracetag_sx2;
    wire [1:0]                               mshr_dbf_rd_tagop_sx1;
    wire [1:0]                               mshr_dbf_rd_dn_tagop_sx1;
    wire [`CACHE_TAG_WIDTH-1:0]              dbf_txdat_match_tag_sx1;
    wire [`CACHE_LINE_WIDTH-1:0]             dbf_txdat_data_sx1;
    wire [`MSHR_ENTRIES_WIDTH-1:0]           dbf_txdat_idx_sx1;
    wire [`CACHE_BE_WIDTH-1:0]               dbf_txdat_be_sx1;
    wire [`HNF_PKTS-1:0]                     dbf_txdat_pe_sx1;
    wire [`CACHE_POISON_WIDTH-1:0]           dbf_txdat_poison_sx1;
    wire [`CACHE_TAGV_WIDTH-1:0]             dbf_txdat_tagv_sx1;
    wire                                     dbf_txdat_valid_sx1;
    wire                                     li_mshr_rxreq_valid_s0;
    wire                                     li_mshr_rxreq_seq_s0;
    wire [3:0]                               li_mshr_rxreq_qos_s0;
    wire [chie_pkg::NID_WIDTH-1:0]           li_mshr_rxreq_srcid_s0;
    wire [11:0]                              li_mshr_rxreq_txnid_s0;
    chie_pkg::req_opcode_e                   li_mshr_rxreq_opcode_s0;
    wire                                     li_mshr_rxreq_stash_sep_s0;
    chie_pkg::size_e                         li_mshr_rxreq_size_s0;
    wire [chie_pkg::REQ_ADDR_WIDTH-1:0]      li_mshr_rxreq_addr_s0;
    wire                                     li_mshr_rxreq_ns_s0;
    wire                                     li_mshr_rxreq_allowretry_s0;
    chie_pkg::order_e                        li_mshr_rxreq_order_s0;
    wire [3:0]                               li_mshr_rxreq_pcrdtype_s0;
    chie_pkg::memattr_s                      li_mshr_rxreq_memattr_s0;
    wire [7:0]                               li_mshr_rxreq_lpid_s0;
    wire [1:0]                               li_mshr_rxreq_tagop_s0;
    wire                                     li_mshr_rxreq_excl_s0;
    wire                                     li_mshr_rxreq_endian_s0;
    wire [chie_pkg::NID_WIDTH-1:0]           li_mshr_rxreq_stashnid_s0;
    wire                                     li_mshr_rxreq_stashnidvalid_s0;
    wire [4:0]                               li_mshr_rxreq_stashlpid_s0;
    wire                                     li_mshr_rxreq_stashlpidvalid_s0;
    wire                                     li_mshr_rxreq_expcompack_s0;
    wire                                     li_mshr_rxreq_tracetag_s0;
    chie_pkg::mpam_s                         li_mshr_rxreq_mpam_s0;
    chie_pkg::req_rsvdc_t                    li_mshr_rxreq_rsvdc_s0;
    wire                                     li_mshr_rxrsp_valid_s0;
    wire [chie_pkg::NID_WIDTH-1:0]           li_mshr_rxrsp_srcid_s0;
    wire [11:0]                              li_mshr_rxrsp_txnid_s0;
    chie_pkg::rsp_opcode_e                   li_mshr_rxrsp_opcode_s0;
    chie_pkg::resp_state_e                   li_mshr_rxrsp_resp_s0;
    chie_pkg::resp_err_e                     li_mshr_rxrsp_resperr_s0;
    wire [2:0]                               li_mshr_rxrsp_fwdstate_s0;
    wire [11:0]                              li_mshr_rxrsp_dbid_s0;
    wire [3:0]                               li_mshr_rxrsp_pcrdtype_s0;
    wire                                     li_mshr_rxrsp_tracetag_s0;
    wire                                     li_mshr_rxdat_valid_s0;
    wire [11:0]                              li_mshr_rxdat_txnid_s0;
    wire [chie_pkg::NID_WIDTH-1:0]           li_mshr_rxdat_srcid_s0;
    wire [11:0]                              li_mshr_rxdat_dbid_s0;
    chie_pkg::dat_opcode_e                   li_mshr_rxdat_opcode_s0;
    chie_pkg::resp_state_e                   li_mshr_rxdat_resp_s0;
    chie_pkg::resp_err_e                     li_mshr_rxdat_resperr_s0;
    wire [3:0]                               li_mshr_rxdat_fwdstate_s0;
    wire [1:0]                               li_mshr_rxdat_dataid_s0;
    wire                                     li_mshr_rxdat_tracetag_s0;
    wire                                     li_dbf_rxdat_valid_s0;
    wire [`MSHR_ENTRIES_WIDTH-1:0]           li_dbf_rxdat_txnid_s0;
    chie_pkg::dat_opcode_e                   li_dbf_rxdat_opcode_s0;
    wire [1:0]                               li_dbf_rxdat_dataid_s0;
    wire [chie_pkg::BE_WIDTH-1:0]            li_dbf_rxdat_be_s0;
    wire [chie_pkg::DATA_WIDTH-1:0]          li_dbf_rxdat_data_s0;
    wire [chie_pkg::POISON_WIDTH-1:0]        li_dbf_rxdat_poison_s0;
    wire [1:0]                               li_dbf_rxdat_tagop_s0;
    wire [chie_pkg::TAG_WIDTH-1:0]           li_dbf_rxdat_tag_s0;
    wire [chie_pkg::TU_WIDTH-1:0]            li_dbf_rxdat_tu_s0;
    wire                                     txrsp_mshr_retryack_won_s1;
    wire                                     txrsp_mshr_pcrdgnt_won_s2;
    wire                                     txrsp_mshr_won_sx1;
    wire                                     txreq_mshr_won_sx1;
    wire                                     txreq_mshr_bypass_won_s1;
    wire                                     txrsp_mshr_bypass_won_s1;
    wire                                     txsnp_mshr_busy_sx1;
    wire                                     txdat_mshr_clr_dbf_busy_valid_sx3;
    wire [`MSHR_ENTRIES_NUM-1:0]             dbf_mshr_be_full_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]             dbf_mshr_tagmatch_pass_sx;
    wire                                     dbf_mshr_be_full_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]             dbf_mshr_tags_full_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]             dbf_mshr_tags_any_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]             dbf_mshr_tags_dirty_sx;
    wire                                     dbf_mshr_tags_full_s0;
    wire [`MSHR_ENTRIES_WIDTH-1:0]           txdat_mshr_clr_dbf_busy_idx_sx3;
    wire [`MSHR_ENTRIES_WIDTH-1:0]           txdat_mshr_rd_idx_sx2;
    wire                                     txdat_mshr_rd_to_rn_sx2;
    wire                                     txdat_mshr_rd_sent_sx2;
    wire                                     txdat_mshr_busy_sx;
    wire [chie_pkg::REQ_ADDR_WIDTH-1:0]      pipe_mshr_addr_sx2_q;
    wire                                     pipe_mshr_addr_valid_sx2_q;
    wire [`MSHR_ENTRIES_WIDTH-1:0]           pipe_mshr_addr_idx_sx2_q;
    wire [`MSHR_ENTRIES_WIDTH-1:0]           l3_mshr_entry_sx7_q;
    wire                                     l3_evict_sx7_q;
    wire [chie_pkg::REQ_ADDR_WIDTH-1:0]      l3_evict_addr_sx7_q;
    wire                                     l3_pipeval_sx7_q;
    chie_pkg::req_opcode_e                   l3_opcode_sx7_q;
    wire                                     l3_memrd_sx7_q;
    wire                                     l3_hit_sx7_q;
    wire                                     l3_hit_d_sx7_q;
    wire                                     l3_sfhit_sx7_q;
    wire                                     l3_rn_absent_sx7_q;
    wire                                     l3_snpdirect_sx7_q;
    wire                                     l3_snpbrd_sx7_q;
    wire [HNF_MSHR_RNF_NUM_PARAM-1:0]        l3_snp_bit_sx7_q;
    wire [HNF_MSHR_RNF_NUM_PARAM-1:0]        l3_stash_bit_sx7_q;
    wire                                     l3_replay_sx7_q;
    wire                                     l3_mshr_wr_op_sx7_q;
    wire                                     mshr_l3_hazard_valid_sx3_q;
    wire                                     mshr_evict_hazard_sx5;
    wire [chie_pkg::REQ_ADDR_WIDTH-1:`CACHE_BLOCK_OFFSET] pipe_evict_cam_addr_sx4;
    wire                                     pipe_evict_cam_valid_sx4;
    wire [`MSHR_ENTRIES_WIDTH-1:0]           pipe_evict_cam_idx_sx4;
    wire [chie_pkg::REQ_ADDR_WIDTH-1:0]      mshr_l3_addr_sx1;
    wire [`MSHR_ENTRIES_WIDTH-1:0]           mshr_dbf_rd_idx_sx1_q;
    wire                                     mshr_dbf_rd_valid_sx1_q;
    wire                                     mshr_dbf_rd_to_rn_sx1_q;
    wire                                     mshr_dbf_atm_set_s0;
    wire [`MSHR_ENTRIES_WIDTH-1:0]           mshr_dbf_atm_idx_s0;
    chie_pkg::req_opcode_e                   mshr_dbf_atm_op_s0;
    wire [5:0]                               mshr_dbf_atm_off_s0;
    wire [6:0]                               mshr_dbf_atm_len_s0;
    wire                                     mshr_dbf_atm_end_s0;
    wire                                     mshr_dbf_rd_atm_sx1;
    wire                                     mshr_dbf_rd_atm_fwd_sx1;
    wire [`CACHE_BE_WIDTH-1:0]               mshr_dbf_rd_atm_be_sx1;
    wire [`HNF_PKTS-1:0]                     mshr_dbf_rd_atm_pe_sx1;
    wire [`HNF_PKTS-1:0]                     mshr_dbf_rd_pe_sx1    ;
    wire [`MSHR_ENTRIES_WIDTH-1:0]           mshr_dbf_home_fill_idx_sx1_q;
    wire                                     mshr_dbf_home_fill_valid_sx1_q;
    wire [`CACHE_BE_WIDTH-1:0]               mshr_dbf_home_fill_be_sx1_q;
    wire [`HNF_PKTS-1:0]                     mshr_dbf_home_fill_pe_sx1_q;
    wire [`MSHR_ENTRIES_WIDTH-1:0]           mshr_dbf_retired_idx_sx1_q;
    wire                                     mshr_dbf_retired_valid_sx1_q;
    wire                                     mshr_l3_req_en_sx1_q;
    wire                                     mshr_l3_dn_err_sx1_q;
    wire                                     mshr_l3_alloc_sx1_q;
    wire [`MSHR_ENTRIES_WIDTH-1:0]           mshr_l3_entry_idx_sx1_q;
    wire                                     mshr_l3_fill_sx1_q;
    chie_pkg::req_opcode_e                   mshr_l3_opcode_sx1_q;
    wire                                     mshr_l3_snoopme_sx1_q;
    wire [chie_pkg::NID_WIDTH-1:0]           mshr_l3_stash_nid_sx1_q;
    wire                                     mshr_l3_stash_v_sx1_q;
    wire [`MSHR_ENTRIES_NUM-1:0]             mshr_stash_pull_issued_sx;
    wire [CHIE_NID_WIDTH_PARAM-1:0]          mshr_l3_rnf_sx1_q;
    wire                                     mshr_l3_fill_dirty_sx1_q;
    wire                                     mshr_l3_seq_retire_sx1_q;
    wire [`LOC_CLINE_WIDTH*`LOC_WAY_NUM-1:0] loc_rd_clines_q;
    wire [`SF_CLINE_WIDTH*`SF_WAY_NUM-1:0]   sf_rd_clines_q;
    wire [`LRU_CLINE_WIDTH-1:0]              lru_rd_data_q;
    wire [`LOC_INDEX_WIDTH-1:0]              loc_index_q;
    wire                                     loc_rd_en_q;
    wire [`LOC_WAY_NUM-1:0]                  loc_wr_ways_q;
    wire [`LOC_CLINE_WIDTH-1:0]              loc_wr_cline_q;
    wire [`SF_INDEX_WIDTH-1:0]               sf_index_q;
    wire                                     sf_rd_en_q;
    wire [`SF_WAY_NUM-1:0]                   sf_wr_ways_q;
    wire [`SF_CLINE_WIDTH-1:0]               sf_wr_cline_q;
    wire [`LOC_INDEX_WIDTH-1:0]              l3_index_q;
    wire [`LOC_WAY_NUM-1:0]                  l3_rd_ways_q;
    wire [`LOC_WAY_NUM-1:0]                  l3_wr_ways_q;
    wire [`LOC_INDEX_WIDTH-1:0]              lru_index_q;
    wire                                     lru_rd_en_q;
    wire                                     lru_wr_en_q;
    wire [`LRU_CLINE_WIDTH-1:0]              lru_wr_data_q;
    wire [`CACHE_LINE_WIDTH-1:0]             l3_rd_data_q;
    wire [`CACHE_POISON_WIDTH-1:0]           l3_rd_poison_q;
    opennoc_hnf_pkg::hnf_tagv_s              l3_rd_tagv_q;
    wire                                     l3_tags_full_sx7_q;
    wire                                     l3_tags_dirty_sx7_q;
    wire [`CACHE_LINE_WIDTH-1:0]             l3_wr_data_q;
    wire [`CACHE_POISON_WIDTH-1:0]           l3_wr_poison_q;
    wire [`CACHE_TAGV_WIDTH-1:0]             l3_wr_tagv_q;
    wire [`LOC_INDEX_WIDTH-1:0]              cpl_l3_index_q;
    wire [`LOC_WAY_NUM-1:0]                  cpl_l3_rd_ways_q;
    wire [`CACHE_LINE_WIDTH-1:0]             dbf_l3_wr_data_q;
    wire [`CACHE_POISON_WIDTH-1:0]           dbf_l3_wr_poison_q;
    wire [`CACHE_TAGV_WIDTH-1:0]             dbf_l3_wr_tagv_q;
    wire [`LOC_WAY_NUM-1:0]                  cpl_l3_wr_ways_q;
    wire [`LOC_INDEX_WIDTH-1:0]              cpl_loc_index_q;
    wire                                     cpl_loc_rd_en_q;
    wire [`LOC_WAY_NUM-1:0]                  cpl_loc_wr_ways_q;
    wire [`LOC_CLINE_WIDTH-1:0]              cpl_loc_wr_cline_q;
    wire [`SF_INDEX_WIDTH-1:0]               cpl_sf_index_q;
    wire                                     cpl_sf_rd_en_q;
    wire [`SF_WAY_NUM-1:0]                   cpl_sf_wr_ways_q;
    wire [`SF_CLINE_WIDTH-1:0]               cpl_sf_wr_cline_q;
    wire [`LOC_INDEX_WIDTH-1:0]              cpl_lru_index_q;
    wire                                     cpl_lru_rd_en_q;
    wire                                     cpl_lru_wr_en_q;
    wire [`LRU_CLINE_WIDTH-1:0]              cpl_lru_wr_data_q;
    wire                                     pipe_dbf_wr_valid_sx9_q;
    wire [`MSHR_ENTRIES_WIDTH-1:0]           pipe_dbf_wr_idx_sx9_q;
    wire                                     pipe_dbf_rd_idx_sx2_valid_q;
    wire [`MSHR_ENTRIES_WIDTH-1:0]           pipe_dbf_rd_idx_sx2_q;

    wire                                     hnf_rxcrd_en;
    wire                                     hnf_lcrd_return_en;
    wire                                     hnf_rxcrd_cnt_full;
    wire                                     hnf_txflit_avail;
    wire                                     hnf_txlink_run;
    wire                                     hnf_qos_active_sx;
    wire [`RNF_NUM-1:0]                      hnf_mshr_snp_outstanding_sx;
    wire [`RNF_NUM-1:0]                      hnf_sysco_snp_en;
    wire [`RNF_NUM-1:0]                      hnf_sysco_snp_gen_en;
    wire [`RNF_NUM-1:0]                      hnf_pipe_snp_chosen_vec_sx;

    chi_link_handshake u_chi_link_handshake(
        .clk                (CLK                ),
        .rst                (RST                ),
        .TXLINKACTIVEREQ    (TXLINKACTIVEREQ    ),
        .TXLINKACTIVEACK    (TXLINKACTIVEACK    ),
        .RXLINKACTIVEREQ    (RXLINKACTIVEREQ    ),
        .RXLINKACTIVEACK    (RXLINKACTIVEACK    ),
        .txlink_state       (                   ),
        .rxlink_state       (                   ),
        .txflit_avail       (hnf_txflit_avail   ),
        .rxcrd_cnt_full     (hnf_rxcrd_cnt_full ),
        .lcrd_return_en     (hnf_lcrd_return_en ),
        .rxcrd_en           (hnf_rxcrd_en       ),
        .txlink_run         (hnf_txlink_run     )
        );

    // CHI E.b Sec 14.7.2 (p.14-460, MUST): TXSACTIVE "must be asserted when the
    // transmitter has flits to send" and "must remain asserted until after the
    // last flit relating to all transactions is sent or received", and Sec 14.7.4
    // (p.14-463) makes it "orthogonal to the LINKACTIVE states" -- so it tracks
    // the Protocol layer's outstanding work, not the link handshake. The tracker
    // occupancy covers a transaction still in progress; the outbound flit
    // availability covers one whose entry has retired with its last flit still
    // queued; and the output registers cover that last flit itself, which is on
    // the wire in the cycle after it leaves the queue. An L-Credit return flit
    // belongs to no transaction (Sec 14.2.3), so it does not hold TXSACTIVE.
    wire hnf_txprot_flitv = (TXREQFLITV & (TXREQFLIT.opcode      != chie_pkg::REQ_REQLCRDRETURN))
                          | (TXRSPFLITV & (TXRSPFLIT.opcode      != chie_pkg::RSP_RSPLCRDRETURN))
                          | (TXSNPFLITV & (TXSNPFLIT.flit.opcode != chie_pkg::SNP_SNPLCRDRETURN))
                          | (TXDATFLITV & (TXDATFLIT.opcode      != chie_pkg::DAT_DATLCRDRETURN));
    assign TXSACTIVE = (hnf_qos_active_sx | hnf_txflit_avail | hnf_txprot_flitv) & (~RST);

    // CHI E.b Sec 15.2.2 (p.15-468, MUST). On SYSCOREQ HIGH the interconnect must
    // "set SYSCOACK HIGH without waiting for responses to any Snoop requests that it
    // has sent after SYSCOREQ goes HIGH" -- so the rise is unconditional. On SYSCOREQ
    // LOW it must "complete all snoop accesses to the interface before it sets
    // SYSCOACK LOW", and "the interface" is one Requester's, which is the scope
    // mshr_snp_outstanding_sx reports per bit -- and SYSCO_SNP_PEND for the snoops of
    // the interconnect's other nodes.
    logic [`RNF_NUM-1:0] syscoreq_q, syscoack_q;
    always_ff @(posedge CLK or posedge RST) begin
        if (RST) syscoreq_q <= {`RNF_NUM{1'b0}};
        else     syscoreq_q <= SYSCOREQ;
    end

    always_ff @(posedge CLK or posedge RST) begin
        if (RST)
            syscoack_q <= {`RNF_NUM{1'b0}};
        else
            for (int i = 0; i < `RNF_NUM; i = i + 1) begin
                if (syscoreq_q[i])                          syscoack_q[i] <= 1'b1;
                else if (!hnf_mshr_snp_outstanding_sx[i] &&
                         !hnf_pipe_snp_chosen_vec_sx[i] &&
                         !SYSCO_SNP_PEND[i])               syscoack_q[i] <= 1'b0;
            end
    end

    assign SYSCOACK = syscoack_q;

    // Table 15-1 (p.15-468, MUST): in Coherency Disconnect the interconnect "must
    // complete outstanding Snoop requests but must not generate new Snoop requests",
    // and in Disabled it sends none. A snoop flit not yet sent is a new one, so it may
    // go only while SYSCOREQ is HIGH as sampled this cycle; hnf_link_txsnp_wrap drops
    // the rest of the fan-out and has hnf_link_rxrsp_parse answer for it.
    assign hnf_sysco_snp_en     = SYSCOREQ;
    // The same table's other half, which is about deciding to snoop rather than
    // about sending: no new Snoop request is generated in Disconnect or Disabled.
    assign hnf_sysco_snp_gen_en = syscoreq_q;

    hnf_link `HNF_PARAM_INST
             u_hnf_link(
                 //inputs
                 .clk                                          (CLK                               ),
                 .rst                                          (RST                               ),
                 .rxcrd_en                                     (hnf_rxcrd_en                      ),
                 .lcrd_return_en                               (hnf_lcrd_return_en                ),
                 .txlink_run                                   (hnf_txlink_run                    ),
                 .rxcrd_cnt_full                               (hnf_rxcrd_cnt_full                ),
                 .txflit_avail                                 (hnf_txflit_avail                  ),
                 .sysco_snp_en                                 (hnf_sysco_snp_en                  ),
                 .rxreqflitv                                   (RXREQFLITV                        ),
                 .rxreqflit                                    (RXREQFLIT                         ),
                 .rxreqflitpend                                (RXREQFLITPEND                     ),
                 .biq_req_valid_s0_q                           (biq_req_valid_s0_q                ),
                 .biq_req_addr_s0_q                            (biq_req_addr_s0_q                 ),
                 .snpq_req_valid_s0                            (snpq_req_valid_s0                 ),
                 .snpq_req_addr_s0                             (SNPQ_REQ_ADDR[chie_pkg::REQ_ADDR_WIDTH-1:0]),
                 .snpq_req_ns_s0                               (SNPQ_REQ_NS                       ),
                 .snpq_req_ready_s0                            (SNPQ_REQ_READY                    ),
                 .li_mshr_rxreq_snpq_s0                        (li_mshr_rxreq_snpq_s0             ),
                 .qos_seq_pool_full_s0_q                       (qos_seq_pool_full_s0_q            ),
                 .rxreq_retry_enable_s0                        (rxreq_retry_enable_s0             ),
                 .rxrspflitv                                   (RXRSPFLITV                        ),
                 .rxrspflit                                    (RXRSPFLIT                         ),
                 .rxrspflitpend                                (RXRSPFLITPEND                     ),
                 .rxdatflitv                                   (RXDATFLITV                        ),
                 .rxdatflit                                    (RXDATFLIT                         ),
                 .rxdatflitpend                                (RXDATFLITPEND                     ),
                 .txreq_lcrdv                                  (TXREQLCRDV                        ),
                 .mshr_txreq_bypass_valid_s1                       (mshr_txreq_bypass_valid_s1            ),
                 .mshr_txreq_bypass_qos_s1                         (mshr_txreq_bypass_qos_s1              ),
                 .mshr_txreq_bypass_txnid_s1                       (mshr_txreq_bypass_txnid_s1            ),
                 .mshr_txreq_bypass_returnnid_s1                   (mshr_txreq_bypass_returnnid_s1        ),
                 .mshr_txreq_bypass_returntxnid_s1                 (mshr_txreq_bypass_returntxnid_s1      ),
                 .mshr_txreq_bypass_opcode_s1                      (mshr_txreq_bypass_opcode_s1           ),
                 .mshr_txreq_bypass_tagop_s1                       (mshr_txreq_bypass_tagop_s1            ),
                 .mshr_txreq_bypass_taggroupid_s1                  (mshr_txreq_bypass_taggroupid_s1       ),
                 .mshr_txreq_bypass_size_s1                        (mshr_txreq_bypass_size_s1             ),
                 .mshr_txreq_bypass_addr_s1                        (mshr_txreq_bypass_addr_s1             ),
                 .mshr_txreq_bypass_ns_s1                          (mshr_txreq_bypass_ns_s1               ),
                 .mshr_txreq_bypass_allowretry_s1                  (mshr_txreq_bypass_allowretry_s1       ),
                 .mshr_txreq_bypass_order_s1                       (mshr_txreq_bypass_order_s1            ),
                 .mshr_txreq_bypass_pcrdtype_s1                    (mshr_txreq_bypass_pcrdtype_s1         ),
                 .mshr_txreq_bypass_memattr_s1                     (mshr_txreq_bypass_memattr_s1          ),
                 .mshr_txreq_bypass_dodwt_s1                       (mshr_txreq_bypass_dodwt_s1            ),
                 .mshr_txreq_bypass_tracetag_s1                    (mshr_txreq_bypass_tracetag_s1         ),
                 .mshr_txreq_bypass_mpam_s1                        (mshr_txreq_bypass_mpam_s1             ),
                 .mshr_txreq_bypass_rsvdc_s1                       (mshr_txreq_bypass_rsvdc_s1            ),
                 .mshr_txreq_valid_sx1_q                       (mshr_txreq_valid_sx1_q            ),
                 .mshr_txreq_qos_sx1                           (mshr_txreq_qos_sx1                ),
                 .mshr_txreq_txnid_sx1_q                       (mshr_txreq_txnid_sx1_q            ),
                 .mshr_txreq_returnnid_sx1                     (mshr_txreq_returnnid_sx1          ),
                 .mshr_txreq_returntxnid_sx1                   (mshr_txreq_returntxnid_sx1        ),
                 .mshr_txreq_opcode_sx1                        (mshr_txreq_opcode_sx1             ),
                 .mshr_txreq_tagop_sx1                         (mshr_txreq_tagop_sx1              ),
                 .mshr_txreq_taggroupid_sx1                    (mshr_txreq_taggroupid_sx1         ),
                 .mshr_txreq_size_sx1                          (mshr_txreq_size_sx1               ),
                 .mshr_txreq_addr_sx1                          (mshr_txreq_addr_sx1               ),
                 .mshr_txreq_ns_sx1                            (mshr_txreq_ns_sx1                 ),
                 .mshr_txreq_allowretry_sx1                    (mshr_txreq_allowretry_sx1         ),
                 .mshr_txreq_order_sx1                         (mshr_txreq_order_sx1              ),
                 .mshr_txreq_pcrdtype_sx1                      (mshr_txreq_pcrdtype_sx1           ),
                 .mshr_txreq_memattr_sx1                       (mshr_txreq_memattr_sx1            ),
                 .mshr_txreq_dodwt_sx1                         (mshr_txreq_dodwt_sx1              ),
                 .mshr_txreq_tracetag_sx1                      (mshr_txreq_tracetag_sx1           ),
                 .mshr_txreq_endian_sx1                        (mshr_txreq_endian_sx1             ),
                 .mshr_txreq_mpam_sx1                          (mshr_txreq_mpam_sx1               ),
                 .mshr_txreq_rsvdc_sx1                         (mshr_txreq_rsvdc_sx1              ),
                 .txrsp_lcrdv                                  (TXRSPLCRDV                        ),
                 .mshr_txrsp_bypass_valid_s1                       (mshr_txrsp_bypass_valid_s1            ),
                 .mshr_txrsp_bypass_qos_s1                         (mshr_txrsp_bypass_qos_s1              ),
                 .mshr_txrsp_bypass_tgtid_s1                       (mshr_txrsp_bypass_tgtid_s1            ),
                 .mshr_txrsp_bypass_txnid_s1                       (mshr_txrsp_bypass_txnid_s1            ),
                 .mshr_txrsp_bypass_opcode_s1                      (mshr_txrsp_bypass_opcode_s1           ),
                 .mshr_txrsp_bypass_resperr_s1                     (mshr_txrsp_bypass_resperr_s1          ),
                 .mshr_txrsp_bypass_dbid_s1                        (mshr_txrsp_bypass_dbid_s1             ),
                 .mshr_txrsp_bypass_tracetag_s1                    (mshr_txrsp_bypass_tracetag_s1         ),
                 .qos_txrsp_retryack_valid_s1                  (qos_txrsp_retryack_valid_s1       ),
                 .qos_txrsp_retryack_qos_s1                    (qos_txrsp_retryack_qos_s1         ),
                 .qos_txrsp_retryack_tgtid_s1                  (qos_txrsp_retryack_tgtid_s1       ),
                 .qos_txrsp_retryack_txnid_s1                  (qos_txrsp_retryack_txnid_s1       ),
                 .qos_txrsp_retryack_pcrdtype_s1               (qos_txrsp_retryack_pcrdtype_s1    ),
                 .qos_txrsp_retryack_tracetag_s1               (qos_txrsp_retryack_tracetag_s1    ),
                 .qos_txrsp_pcrdgnt_valid_s2                   (qos_txrsp_pcrdgnt_valid_s2        ),
                 .qos_txrsp_pcrdgnt_qos_s2                     (qos_txrsp_pcrdgnt_qos_s2          ),
                 .qos_txrsp_pcrdgnt_tgtid_s2                   (qos_txrsp_pcrdgnt_tgtid_s2        ),
                 .qos_txrsp_pcrdgnt_pcrdtype_s2                (qos_txrsp_pcrdgnt_pcrdtype_s2     ),
                 .mshr_txrsp_valid_sx1_q                       (mshr_txrsp_valid_sx1_q            ),
                 .mshr_txrsp_qos_sx1                           (mshr_txrsp_qos_sx1                ),
                 .mshr_txrsp_tgtid_sx1                         (mshr_txrsp_tgtid_sx1              ),
                 .mshr_txrsp_txnid_sx1_q                       (mshr_txrsp_txnid_sx1_q            ),
                 .mshr_txrsp_opcode_sx1                        (mshr_txrsp_opcode_sx1             ),
                 .mshr_txrsp_resperr_sx1                       (mshr_txrsp_resperr_sx1            ),
                 .mshr_txrsp_resp_sx1                          (mshr_txrsp_resp_sx1               ),
                 .mshr_txrsp_dbid_sx1                          (mshr_txrsp_dbid_sx1               ),
                 .mshr_txrsp_tracetag_sx1                      (mshr_txrsp_tracetag_sx1           ),
                 .txsnp_lcrdv                                  (TXSNPLCRDV                        ),
                 .mshr_txsnp_valid_sx1_q                       (mshr_txsnp_valid_sx1_q            ),
                 .mshr_txsnp_qos_sx1                           (mshr_txsnp_qos_sx1                ),
                 .mshr_txsnp_txnid_sx1_q                       (mshr_txsnp_txnid_sx1_q            ),
                 .mshr_txsnp_fwdnid_sx1                        (mshr_txsnp_fwdnid_sx1             ),
                 .mshr_txsnp_fwdtxnid_sx1                      (mshr_txsnp_fwdtxnid_sx1           ),
                 .mshr_txsnp_opcode_sx1                        (mshr_txsnp_opcode_sx1             ),
                 .mshr_txsnp_addr_sx1                          (mshr_txsnp_addr_sx1               ),
                 .mshr_txsnp_ns_sx1                            (mshr_txsnp_ns_sx1                 ),
                 .mshr_txsnp_rettosrc_sx1                      (mshr_txsnp_rettosrc_sx1           ),
                 .mshr_txsnp_tracetag_sx1                      (mshr_txsnp_tracetag_sx1           ),
                 .mshr_txsnp_mpam_sx1                          (mshr_txsnp_mpam_sx1               ),
                 .mshr_txsnp_rn_vec_sx1                        (mshr_txsnp_rn_vec_sx1             ),
                 .mshr_txsnp_stash_vec_sx1                     (mshr_txsnp_stash_vec_sx1          ),
                 .mshr_txsnp_stash_opcode_sx1                  (mshr_txsnp_stash_opcode_sx1       ),
                 .mshr_txsnp_stash_lpid_sx1                    (mshr_txsnp_stash_lpid_sx1         ),
                 .txdat_lcrdv                                  (TXDATLCRDV                        ),
                 .mshr_txdat_tgtid_sx2                         (mshr_txdat_tgtid_sx2              ),
                 .mshr_txdat_txnid_sx2                         (mshr_txdat_txnid_sx2              ),
                 .mshr_txdat_opcode_sx2                        (mshr_txdat_opcode_sx2             ),
                 .mshr_txdat_resp_sx2                          (mshr_txdat_resp_sx2               ),
                 .mshr_txdat_resperr_sx2                       (mshr_txdat_resperr_sx2            ),
                 .mshr_txdat_dbid_sx2                          (mshr_txdat_dbid_sx2               ),
                 .mshr_txdat_ccid_sx2                          (mshr_txdat_ccid_sx2               ),
                 .mshr_txdat_tracetag_sx2                      (mshr_txdat_tracetag_sx2           ),
                 .mshr_dbf_rd_tagop_sx1                        (mshr_dbf_rd_tagop_sx1             ),
                 .mshr_dbf_rd_dn_tagop_sx1                     (mshr_dbf_rd_dn_tagop_sx1          ),
                 .dbf_txdat_data_sx1                           (dbf_txdat_data_sx1                ),
                 .dbf_txdat_idx_sx1                            (dbf_txdat_idx_sx1                 ),
                 .dbf_txdat_be_sx1                             (dbf_txdat_be_sx1                  ),
                 .dbf_txdat_pe_sx1                             (dbf_txdat_pe_sx1                  ),
                 .dbf_txdat_poison_sx1                         (dbf_txdat_poison_sx1              ),
                 .dbf_txdat_tagv_sx1                           (dbf_txdat_tagv_sx1                ),
                 .dbf_txdat_match_tag_sx1                      (dbf_txdat_match_tag_sx1           ),
                 .mshr_dbf_rd_to_rn_sx1_q                      (mshr_dbf_rd_to_rn_sx1_q           ),
                 .dbf_txdat_valid_sx1                          (dbf_txdat_valid_sx1               ),

                 //outputs
                 .rxreq_lcrdv                                  (RXREQLCRDV                        ),
                 .li_mshr_rxreq_valid_s0                       (li_mshr_rxreq_valid_s0            ),
                 .li_mshr_rxreq_seq_s0                         (li_mshr_rxreq_seq_s0              ),
                 .li_mshr_rxreq_qos_s0                         (li_mshr_rxreq_qos_s0              ),
                 .li_mshr_rxreq_srcid_s0                       (li_mshr_rxreq_srcid_s0            ),
                 .li_mshr_rxreq_txnid_s0                       (li_mshr_rxreq_txnid_s0            ),
                 .li_mshr_rxreq_opcode_s0                      (li_mshr_rxreq_opcode_s0           ),
                 .li_mshr_rxreq_stash_sep_s0                   (li_mshr_rxreq_stash_sep_s0        ),
                 .li_mshr_rxreq_size_s0                        (li_mshr_rxreq_size_s0             ),
                 .li_mshr_rxreq_addr_s0                        (li_mshr_rxreq_addr_s0             ),
                 .li_mshr_rxreq_ns_s0                          (li_mshr_rxreq_ns_s0               ),
                 .li_mshr_rxreq_allowretry_s0                  (li_mshr_rxreq_allowretry_s0       ),
                 .li_mshr_rxreq_order_s0                       (li_mshr_rxreq_order_s0            ),
                 .li_mshr_rxreq_pcrdtype_s0                    (li_mshr_rxreq_pcrdtype_s0         ),
                 .li_mshr_rxreq_memattr_s0                     (li_mshr_rxreq_memattr_s0          ),
                 .li_mshr_rxreq_lpid_s0                        (li_mshr_rxreq_lpid_s0             ),
                 .li_mshr_rxreq_tagop_s0                       (li_mshr_rxreq_tagop_s0            ),
                 .li_mshr_rxreq_excl_s0                        (li_mshr_rxreq_excl_s0             ),
                 .li_mshr_rxreq_endian_s0                      (li_mshr_rxreq_endian_s0           ),
                 .li_mshr_rxreq_stashnid_s0                    (li_mshr_rxreq_stashnid_s0         ),
                 .li_mshr_rxreq_stashnidvalid_s0               (li_mshr_rxreq_stashnidvalid_s0    ),
                 .li_mshr_rxreq_stashlpid_s0                   (li_mshr_rxreq_stashlpid_s0        ),
                 .li_mshr_rxreq_stashlpidvalid_s0              (li_mshr_rxreq_stashlpidvalid_s0   ),
                 .li_mshr_rxreq_expcompack_s0                  (li_mshr_rxreq_expcompack_s0       ),
                 .li_mshr_rxreq_tracetag_s0                    (li_mshr_rxreq_tracetag_s0         ),
                 .li_mshr_rxreq_mpam_s0                        (li_mshr_rxreq_mpam_s0             ),
                 .li_mshr_rxreq_rsvdc_s0                       (li_mshr_rxreq_rsvdc_s0            ),
                 .rxrsp_lcrdv                                  (RXRSPLCRDV                        ),
                 .li_mshr_rxrsp_valid_s0                       (li_mshr_rxrsp_valid_s0            ),
                 .li_mshr_rxrsp_srcid_s0                       (li_mshr_rxrsp_srcid_s0            ),
                 .li_mshr_rxrsp_txnid_s0                       (li_mshr_rxrsp_txnid_s0            ),
                 .li_mshr_rxrsp_opcode_s0                      (li_mshr_rxrsp_opcode_s0           ),
                 .li_mshr_rxrsp_resp_s0                        (li_mshr_rxrsp_resp_s0             ),
                 .li_mshr_rxrsp_resperr_s0                     (li_mshr_rxrsp_resperr_s0          ),
                 .li_mshr_rxrsp_fwdstate_s0                    (li_mshr_rxrsp_fwdstate_s0         ),
                 .li_mshr_rxrsp_dbid_s0                        (li_mshr_rxrsp_dbid_s0             ),
                 .li_mshr_rxrsp_pcrdtype_s0                    (li_mshr_rxrsp_pcrdtype_s0         ),
                 .li_mshr_rxrsp_tracetag_s0                    (li_mshr_rxrsp_tracetag_s0         ),
                 .rxdat_lcrdv                                  (RXDATLCRDV                        ),
                 .li_mshr_rxdat_valid_s0                       (li_mshr_rxdat_valid_s0            ),
                 .li_mshr_rxdat_txnid_s0                       (li_mshr_rxdat_txnid_s0            ),
                 .li_mshr_rxdat_srcid_s0                       (li_mshr_rxdat_srcid_s0            ),
                 .li_mshr_rxdat_dbid_s0                        (li_mshr_rxdat_dbid_s0             ),
                 .li_mshr_rxdat_opcode_s0                      (li_mshr_rxdat_opcode_s0           ),
                 .li_mshr_rxdat_resp_s0                        (li_mshr_rxdat_resp_s0             ),
                 .li_mshr_rxdat_resperr_s0                     (li_mshr_rxdat_resperr_s0          ),
                 .li_mshr_rxdat_fwdstate_s0                    (li_mshr_rxdat_fwdstate_s0         ),
                 .li_mshr_rxdat_dataid_s0                      (li_mshr_rxdat_dataid_s0           ),
                 .li_mshr_rxdat_tracetag_s0                    (li_mshr_rxdat_tracetag_s0         ),
                 .li_dbf_rxdat_valid_s0                        (li_dbf_rxdat_valid_s0             ),
                 .li_dbf_rxdat_txnid_s0                        (li_dbf_rxdat_txnid_s0             ),
                 .li_dbf_rxdat_opcode_s0                       (li_dbf_rxdat_opcode_s0            ),
                 .li_dbf_rxdat_dataid_s0                       (li_dbf_rxdat_dataid_s0            ),
                 .li_dbf_rxdat_be_s0                           (li_dbf_rxdat_be_s0                ),
                 .li_dbf_rxdat_data_s0                         (li_dbf_rxdat_data_s0              ),
                 .li_dbf_rxdat_poison_s0                       (li_dbf_rxdat_poison_s0            ),
                 .li_dbf_rxdat_tagop_s0                        (li_dbf_rxdat_tagop_s0             ),
                 .li_dbf_rxdat_tag_s0                          (li_dbf_rxdat_tag_s0               ),
                 .li_dbf_rxdat_tu_s0                           (li_dbf_rxdat_tu_s0                ),
                 .txreqflitv                                   (TXREQFLITV                        ),
                 .txreqflit                                    (TXREQFLIT                         ),
                 .txreqflitpend                                (TXREQFLITPEND                     ),
                 .txrspflitv                                   (TXRSPFLITV                        ),
                 .txrspflit                                    (TXRSPFLIT                         ),
                 .txrspflitpend                                (TXRSPFLITPEND                     ),
                 .txrsp_mshr_retryack_won_s1                   (txrsp_mshr_retryack_won_s1        ),
                 .txrsp_mshr_pcrdgnt_won_s2                    (txrsp_mshr_pcrdgnt_won_s2         ),
                 .txrsp_mshr_won_sx1                           (txrsp_mshr_won_sx1                ),
                 .txreq_mshr_won_sx1                           (txreq_mshr_won_sx1                ),
                 .txreq_mshr_bypass_won_s1                         (txreq_mshr_bypass_won_s1              ),
                 .txrsp_mshr_bypass_won_s1                         (txrsp_mshr_bypass_won_s1              ),
                 .txsnpflitv                                   (TXSNPFLITV                        ),
                 .txsnpflit                                    (TXSNPFLIT                         ),
                 .txsnpflitpend                                (TXSNPFLITPEND                     ),
                 .txsnp_mshr_busy_sx1                          (txsnp_mshr_busy_sx1               ),
                 .txdatflitv                                   (TXDATFLITV                        ),
                 .txdatflit                                    (TXDATFLIT                         ),
                 .txdatflitpend                                (TXDATFLITPEND                     ),
                 .txdat_mshr_clr_dbf_busy_valid_sx3            (txdat_mshr_clr_dbf_busy_valid_sx3 ),
                 .txdat_mshr_clr_dbf_busy_idx_sx3              (txdat_mshr_clr_dbf_busy_idx_sx3   ),
                 .txdat_mshr_rd_idx_sx2                        (txdat_mshr_rd_idx_sx2             ),
                 .txdat_mshr_rd_to_rn_sx2                      (txdat_mshr_rd_to_rn_sx2           ),
                 .txdat_mshr_rd_sent_sx2                       (txdat_mshr_rd_sent_sx2            ),
                 .txdat_mshr_busy_sx                           (txdat_mshr_busy_sx                )
             );

    hnf_mshr `HNF_PARAM_INST
             u_hnf_mshr(
                 //inputs
                 .clk                                          (CLK                               ),
                 .rst                                          (RST                               ),
                 .sysco_snp_gen_en                             (hnf_sysco_snp_gen_en              ),
                 .bcast_cmo                                    (BROADCASTCACHEMAINTENANCE         ),
                 .bcast_persist                                (BROADCASTPERSIST                  ),
                 .bcast_atomic                                 (BROADCASTATOMIC                   ),
                 .li_mshr_rxreq_valid_s0                       (li_mshr_rxreq_valid_s0            ),
                 .li_mshr_rxreq_seq_s0                         (li_mshr_rxreq_seq_s0              ),
                 .li_mshr_rxreq_snpq_s0                        (li_mshr_rxreq_snpq_s0             ),
                 .snpq_req_rn_s0                               (SNPQ_REQ_RN                       ),
                 .li_mshr_rxreq_qos_s0                         (li_mshr_rxreq_qos_s0              ),
                 .li_mshr_rxreq_srcid_s0                       (li_mshr_rxreq_srcid_s0            ),
                 .li_mshr_rxreq_txnid_s0                       (li_mshr_rxreq_txnid_s0            ),
                 .li_mshr_rxreq_opcode_s0                      (li_mshr_rxreq_opcode_s0           ),
                 .li_mshr_rxreq_stash_sep_s0                   (li_mshr_rxreq_stash_sep_s0        ),
                 .li_mshr_rxreq_size_s0                        (li_mshr_rxreq_size_s0             ),
                 .li_mshr_rxreq_addr_s0                        (li_mshr_rxreq_addr_s0             ),
                 .li_mshr_rxreq_ns_s0                          (li_mshr_rxreq_ns_s0               ),
                 .li_mshr_rxreq_allowretry_s0                  (li_mshr_rxreq_allowretry_s0       ),
                 .li_mshr_rxreq_order_s0                       (li_mshr_rxreq_order_s0            ),
                 .li_mshr_rxreq_pcrdtype_s0                    (li_mshr_rxreq_pcrdtype_s0         ),
                 .li_mshr_rxreq_memattr_s0                     (li_mshr_rxreq_memattr_s0          ),
                 .li_mshr_rxreq_lpid_s0                        (li_mshr_rxreq_lpid_s0             ),
                 .li_mshr_rxreq_tagop_s0                       (li_mshr_rxreq_tagop_s0            ),
                 .li_mshr_rxreq_excl_s0                        (li_mshr_rxreq_excl_s0             ),
                 .li_mshr_rxreq_endian_s0                      (li_mshr_rxreq_endian_s0           ),
                 .li_mshr_rxreq_stashnid_s0                    (li_mshr_rxreq_stashnid_s0         ),
                 .li_mshr_rxreq_stashnidvalid_s0               (li_mshr_rxreq_stashnidvalid_s0    ),
                 .li_mshr_rxreq_stashlpid_s0                   (li_mshr_rxreq_stashlpid_s0        ),
                 .li_mshr_rxreq_stashlpidvalid_s0              (li_mshr_rxreq_stashlpidvalid_s0   ),
                 .li_mshr_rxreq_expcompack_s0                  (li_mshr_rxreq_expcompack_s0       ),
                 .li_mshr_rxreq_tracetag_s0                    (li_mshr_rxreq_tracetag_s0         ),
                 .li_mshr_rxreq_mpam_s0                        (li_mshr_rxreq_mpam_s0             ),
                 .li_mshr_rxreq_rsvdc_s0                       (li_mshr_rxreq_rsvdc_s0            ),
                 .txrsp_mshr_retryack_won_s1                   (txrsp_mshr_retryack_won_s1        ),
                 .txrsp_mshr_pcrdgnt_won_s2                    (txrsp_mshr_pcrdgnt_won_s2         ),
                 .txreq_mshr_bypass_won_s1                         (txreq_mshr_bypass_won_s1              ),
                 .txrsp_mshr_bypass_won_s1                         (txrsp_mshr_bypass_won_s1              ),
                 .pipe_mshr_addr_sx2_q                         (pipe_mshr_addr_sx2_q              ),
                 .pipe_mshr_addr_valid_sx2_q                   (pipe_mshr_addr_valid_sx2_q        ),
                 .pipe_mshr_addr_idx_sx2_q                     (pipe_mshr_addr_idx_sx2_q          ),
                 .l3_mshr_entry_sx7_q                          (l3_mshr_entry_sx7_q               ),
                 .l3_evict_sx7_q                               (l3_evict_sx7_q                    ),
                 .l3_tags_full_sx7_q                           (l3_tags_full_sx7_q                ),
                 .l3_tags_dirty_sx7_q                          (l3_tags_dirty_sx7_q               ),
                 .l3_evict_addr_sx7_q                          (l3_evict_addr_sx7_q               ),
                 .li_mshr_rxdat_valid_s0                       (li_mshr_rxdat_valid_s0            ),
                 .li_mshr_rxdat_txnid_s0                       (li_mshr_rxdat_txnid_s0            ),
                 .li_mshr_rxdat_srcid_s0                       (li_mshr_rxdat_srcid_s0            ),
                 .li_mshr_rxdat_dbid_s0                        (li_mshr_rxdat_dbid_s0             ),
                 .li_mshr_rxdat_opcode_s0                      (li_mshr_rxdat_opcode_s0           ),
                 .li_mshr_rxdat_resp_s0                        (li_mshr_rxdat_resp_s0             ),
                 .li_mshr_rxdat_resperr_s0                     (li_mshr_rxdat_resperr_s0          ),
                 .li_mshr_rxdat_fwdstate_s0                    (li_mshr_rxdat_fwdstate_s0         ),
                 .li_mshr_rxdat_dataid_s0                      (li_mshr_rxdat_dataid_s0           ),
                 .li_mshr_rxdat_tracetag_s0                    (li_mshr_rxdat_tracetag_s0         ),
                 .li_mshr_rxrsp_valid_s0                       (li_mshr_rxrsp_valid_s0            ),
                 .li_mshr_rxrsp_srcid_s0                       (li_mshr_rxrsp_srcid_s0            ),
                 .li_mshr_rxrsp_txnid_s0                       (li_mshr_rxrsp_txnid_s0            ),
                 .li_mshr_rxrsp_opcode_s0                      (li_mshr_rxrsp_opcode_s0           ),
                 .li_mshr_rxrsp_resp_s0                        (li_mshr_rxrsp_resp_s0             ),
                 .li_mshr_rxrsp_resperr_s0                     (li_mshr_rxrsp_resperr_s0          ),
                 .li_mshr_rxrsp_fwdstate_s0                    (li_mshr_rxrsp_fwdstate_s0         ),
                 .li_mshr_rxrsp_dbid_s0                        (li_mshr_rxrsp_dbid_s0             ),
                 .li_mshr_rxrsp_pcrdtype_s0                    (li_mshr_rxrsp_pcrdtype_s0         ),
                 .li_mshr_rxrsp_tracetag_s0                    (li_mshr_rxrsp_tracetag_s0         ),
                 .txreq_mshr_won_sx1                           (txreq_mshr_won_sx1                ),
                 .txrsp_mshr_won_sx1                           (txrsp_mshr_won_sx1                ),
                 .txsnp_mshr_busy_sx1                          (txsnp_mshr_busy_sx1               ),
                 .txdat_mshr_busy_sx                           (txdat_mshr_busy_sx                ),
                 .txdat_mshr_rd_idx_sx2                        (txdat_mshr_rd_idx_sx2             ),
                 .txdat_mshr_rd_to_rn_sx2                      (txdat_mshr_rd_to_rn_sx2           ),
                 .txdat_mshr_rd_sent_sx2                       (txdat_mshr_rd_sent_sx2            ),
                 .txdat_mshr_clr_dbf_busy_valid_sx3            (txdat_mshr_clr_dbf_busy_valid_sx3 ),
                 .dbf_mshr_be_full_sx                          (dbf_mshr_be_full_sx               ),
                 .dbf_mshr_tagmatch_pass_sx                    (dbf_mshr_tagmatch_pass_sx         ),
                 .dbf_mshr_be_full_s0                          (dbf_mshr_be_full_s0               ),
                 .dbf_mshr_tags_full_sx                        (dbf_mshr_tags_full_sx             ),
                 .dbf_mshr_tags_any_sx                         (dbf_mshr_tags_any_sx              ),
                 .dbf_mshr_tags_dirty_sx                       (dbf_mshr_tags_dirty_sx            ),
                 .dbf_mshr_tags_full_s0                        (dbf_mshr_tags_full_s0             ),
                 .txdat_mshr_clr_dbf_busy_idx_sx3              (txdat_mshr_clr_dbf_busy_idx_sx3   ),
                 .l3_opcode_sx7_q                              (l3_opcode_sx7_q                   ),
                 .l3_memrd_sx7_q                               (l3_memrd_sx7_q                    ),
                 .l3_hit_sx7_q                                 (l3_hit_sx7_q                      ),
                 .l3_sfhit_sx7_q                               (l3_sfhit_sx7_q                    ),
                 .l3_rn_absent_sx7_q                           (l3_rn_absent_sx7_q                ),
                 .l3_pipeval_sx7_q                             (l3_pipeval_sx7_q                  ),
                 .l3_mshr_wr_op_sx7_q                          (l3_mshr_wr_op_sx7_q | ~(&notify_reg)),
                 .l3_snpdirect_sx7_q                           (l3_snpdirect_sx7_q                ),
                 .l3_snpbrd_sx7_q                              (l3_snpbrd_sx7_q                   ),
                 .l3_snp_bit_sx7_q                             (l3_snp_bit_sx7_q                  ),
                 .l3_stash_bit_sx7_q                           (l3_stash_bit_sx7_q                ),
                 .l3_replay_sx7_q                              (l3_replay_sx7_q                   ),
                 .l3_hit_d_sx7_q                               (l3_hit_d_sx7_q                    ),

                 //outputs
                 .mshr_txrsp_bypass_valid_s1                       (mshr_txrsp_bypass_valid_s1            ),
                 .mshr_txrsp_bypass_qos_s1                         (mshr_txrsp_bypass_qos_s1              ),
                 .mshr_txrsp_bypass_tgtid_s1                       (mshr_txrsp_bypass_tgtid_s1            ),
                 .mshr_txrsp_bypass_txnid_s1                       (mshr_txrsp_bypass_txnid_s1            ),
                 .mshr_txrsp_bypass_opcode_s1                      (mshr_txrsp_bypass_opcode_s1           ),
                 .mshr_txrsp_bypass_resperr_s1                     (mshr_txrsp_bypass_resperr_s1          ),
                 .mshr_txrsp_bypass_dbid_s1                        (mshr_txrsp_bypass_dbid_s1             ),
                 .mshr_txrsp_bypass_tracetag_s1                    (mshr_txrsp_bypass_tracetag_s1         ),
                 .mshr_txreq_bypass_valid_s1                       (mshr_txreq_bypass_valid_s1            ),
                 .mshr_txreq_bypass_qos_s1                         (mshr_txreq_bypass_qos_s1              ),
                 .mshr_txreq_bypass_txnid_s1                       (mshr_txreq_bypass_txnid_s1            ),
                 .mshr_txreq_bypass_returnnid_s1                   (mshr_txreq_bypass_returnnid_s1        ),
                 .mshr_txreq_bypass_returntxnid_s1                 (mshr_txreq_bypass_returntxnid_s1      ),
                 .mshr_txreq_bypass_opcode_s1                      (mshr_txreq_bypass_opcode_s1           ),
                 .mshr_txreq_bypass_tagop_s1                       (mshr_txreq_bypass_tagop_s1            ),
                 .mshr_txreq_bypass_taggroupid_s1                  (mshr_txreq_bypass_taggroupid_s1       ),
                 .mshr_txreq_bypass_size_s1                        (mshr_txreq_bypass_size_s1             ),
                 .mshr_txreq_bypass_addr_s1                        (mshr_txreq_bypass_addr_s1             ),
                 .mshr_txreq_bypass_ns_s1                          (mshr_txreq_bypass_ns_s1               ),
                 .mshr_txreq_bypass_allowretry_s1                  (mshr_txreq_bypass_allowretry_s1       ),
                 .mshr_txreq_bypass_order_s1                       (mshr_txreq_bypass_order_s1            ),
                 .mshr_txreq_bypass_pcrdtype_s1                    (mshr_txreq_bypass_pcrdtype_s1         ),
                 .mshr_txreq_bypass_memattr_s1                     (mshr_txreq_bypass_memattr_s1          ),
                 .mshr_txreq_bypass_dodwt_s1                       (mshr_txreq_bypass_dodwt_s1            ),
                 .mshr_txreq_bypass_tracetag_s1                    (mshr_txreq_bypass_tracetag_s1         ),
                 .mshr_txreq_bypass_mpam_s1                        (mshr_txreq_bypass_mpam_s1             ),
                 .mshr_txreq_bypass_rsvdc_s1                       (mshr_txreq_bypass_rsvdc_s1            ),
                 .qos_txrsp_retryack_valid_s1                  (qos_txrsp_retryack_valid_s1       ),
                 .qos_txrsp_retryack_qos_s1                    (qos_txrsp_retryack_qos_s1         ),
                 .qos_txrsp_retryack_tgtid_s1                  (qos_txrsp_retryack_tgtid_s1       ),
                 .qos_txrsp_retryack_txnid_s1                  (qos_txrsp_retryack_txnid_s1       ),
                 .qos_txrsp_retryack_pcrdtype_s1               (qos_txrsp_retryack_pcrdtype_s1    ),
                 .qos_txrsp_retryack_tracetag_s1               (qos_txrsp_retryack_tracetag_s1    ),
                 .qos_txrsp_pcrdgnt_valid_s2                   (qos_txrsp_pcrdgnt_valid_s2        ),
                 .qos_txrsp_pcrdgnt_qos_s2                     (qos_txrsp_pcrdgnt_qos_s2          ),
                 .qos_txrsp_pcrdgnt_tgtid_s2                   (qos_txrsp_pcrdgnt_tgtid_s2        ),
                 .qos_txrsp_pcrdgnt_pcrdtype_s2                (qos_txrsp_pcrdgnt_pcrdtype_s2     ),
                 .rxreq_retry_enable_s0                        (rxreq_retry_enable_s0             ),
                 .qos_seq_pool_full_s0_q                       (qos_seq_pool_full_s0_q            ),
                 .snpq_rsp_valid                               (SNPQ_RSP_VALID                    ),
                 .snpq_rsp_sent                                (SNPQ_RSP_SENT                     ),
                 .snpq_rsp_resp                                (SNPQ_RSP_RESP                     ),
                 .snpq_rsp_resperr                             (SNPQ_RSP_RESPERR                  ),
                 .qos_active_sx                                (hnf_qos_active_sx                 ),
                 .mshr_txsnp_addr_sx1                          (mshr_txsnp_addr_sx1               ),
                 .mshr_txreq_addr_sx1                          (mshr_txreq_addr_sx1               ),
                 .mshr_l3_hazard_valid_sx3_q                   (mshr_l3_hazard_valid_sx3_q        ),
                 .pipe_evict_cam_addr_sx4                      (pipe_evict_cam_addr_sx4           ),
                 .pipe_evict_cam_valid_sx4                     (pipe_evict_cam_valid_sx4          ),
                 .pipe_evict_cam_idx_sx4                       (pipe_evict_cam_idx_sx4            ),
                 .mshr_evict_hazard_sx5                        (mshr_evict_hazard_sx5             ),
                 .mshr_l3_addr_sx1                             (mshr_l3_addr_sx1                  ),
                 .mshr_dbf_rd_idx_sx1_q                        (mshr_dbf_rd_idx_sx1_q             ),
                 .mshr_dbf_rd_valid_sx1_q                      (mshr_dbf_rd_valid_sx1_q           ),
                 .mshr_dbf_rd_to_rn_sx1_q                      (mshr_dbf_rd_to_rn_sx1_q           ),
                 .mshr_dbf_atm_set_s0                          (mshr_dbf_atm_set_s0),
                 .mshr_dbf_atm_idx_s0                          (mshr_dbf_atm_idx_s0),
                 .mshr_dbf_atm_op_s0                           (mshr_dbf_atm_op_s0),
                 .mshr_dbf_atm_off_s0                          (mshr_dbf_atm_off_s0),
                 .mshr_dbf_atm_len_s0                          (mshr_dbf_atm_len_s0),
                 .mshr_dbf_atm_end_s0                          (mshr_dbf_atm_end_s0),
                 .mshr_dbf_rd_atm_sx1                          (mshr_dbf_rd_atm_sx1),
                 .mshr_dbf_rd_atm_fwd_sx1                          (mshr_dbf_rd_atm_fwd_sx1),
                 .mshr_dbf_rd_atm_be_sx1                       (mshr_dbf_rd_atm_be_sx1),
                 .mshr_dbf_rd_atm_pe_sx1                       (mshr_dbf_rd_atm_pe_sx1),
                 .mshr_dbf_rd_pe_sx1                           (mshr_dbf_rd_pe_sx1),
                 .mshr_dbf_home_fill_idx_sx1_q                 (mshr_dbf_home_fill_idx_sx1_q       ),
                 .mshr_dbf_home_fill_valid_sx1_q               (mshr_dbf_home_fill_valid_sx1_q     ),
                 .mshr_dbf_home_fill_be_sx1_q                  (mshr_dbf_home_fill_be_sx1_q        ),
                 .mshr_dbf_home_fill_pe_sx1_q                  (mshr_dbf_home_fill_pe_sx1_q        ),
                 .mshr_dbf_retired_idx_sx1_q                   (mshr_dbf_retired_idx_sx1_q        ),
                 .mshr_dbf_retired_valid_sx1_q                 (mshr_dbf_retired_valid_sx1_q      ),
                 .mshr_txreq_valid_sx1_q                       (mshr_txreq_valid_sx1_q            ),
                 .mshr_txreq_qos_sx1                           (mshr_txreq_qos_sx1                ),
                 .mshr_txreq_txnid_sx1_q                       (mshr_txreq_txnid_sx1_q            ),
                 .mshr_txreq_returnnid_sx1                     (mshr_txreq_returnnid_sx1          ),
                 .mshr_txreq_returntxnid_sx1                   (mshr_txreq_returntxnid_sx1        ),
                 .mshr_txreq_opcode_sx1                        (mshr_txreq_opcode_sx1             ),
                 .mshr_txreq_tagop_sx1                         (mshr_txreq_tagop_sx1              ),
                 .mshr_txreq_taggroupid_sx1                    (mshr_txreq_taggroupid_sx1         ),
                 .mshr_txreq_size_sx1                          (mshr_txreq_size_sx1               ),
                 .mshr_txreq_ns_sx1                            (mshr_txreq_ns_sx1                 ),
                 .mshr_txreq_allowretry_sx1                    (mshr_txreq_allowretry_sx1         ),
                 .mshr_txreq_order_sx1                         (mshr_txreq_order_sx1              ),
                 .mshr_txreq_pcrdtype_sx1                      (mshr_txreq_pcrdtype_sx1           ),
                 .mshr_snp_outstanding_sx                      (hnf_mshr_snp_outstanding_sx       ),
                 .mshr_txreq_memattr_sx1                       (mshr_txreq_memattr_sx1            ),
                 .mshr_txreq_dodwt_sx1                         (mshr_txreq_dodwt_sx1              ),
                 .mshr_txreq_tracetag_sx1                      (mshr_txreq_tracetag_sx1           ),
                 .mshr_txreq_endian_sx1                        (mshr_txreq_endian_sx1             ),
                 .mshr_txreq_mpam_sx1                          (mshr_txreq_mpam_sx1               ),
                 .mshr_txreq_rsvdc_sx1                         (mshr_txreq_rsvdc_sx1              ),
                 .mshr_txrsp_valid_sx1_q                       (mshr_txrsp_valid_sx1_q            ),
                 .mshr_txrsp_qos_sx1                           (mshr_txrsp_qos_sx1                ),
                 .mshr_txrsp_tgtid_sx1                         (mshr_txrsp_tgtid_sx1              ),
                 .mshr_txrsp_txnid_sx1_q                       (mshr_txrsp_txnid_sx1_q            ),
                 .mshr_txrsp_opcode_sx1                        (mshr_txrsp_opcode_sx1             ),
                 .mshr_txrsp_resperr_sx1                       (mshr_txrsp_resperr_sx1            ),
                 .mshr_txrsp_resp_sx1                          (mshr_txrsp_resp_sx1               ),
                 .mshr_txrsp_dbid_sx1                          (mshr_txrsp_dbid_sx1               ),
                 .mshr_txrsp_tracetag_sx1                      (mshr_txrsp_tracetag_sx1           ),
                 .mshr_txsnp_valid_sx1_q                       (mshr_txsnp_valid_sx1_q            ),
                 .mshr_txsnp_qos_sx1                           (mshr_txsnp_qos_sx1                ),
                 .mshr_txsnp_txnid_sx1_q                       (mshr_txsnp_txnid_sx1_q            ),
                 .mshr_txsnp_fwdnid_sx1                        (mshr_txsnp_fwdnid_sx1             ),
                 .mshr_txsnp_fwdtxnid_sx1                      (mshr_txsnp_fwdtxnid_sx1           ),
                 .mshr_txsnp_opcode_sx1                        (mshr_txsnp_opcode_sx1             ),
                 .mshr_txsnp_ns_sx1                            (mshr_txsnp_ns_sx1                 ),
                 .mshr_txsnp_rettosrc_sx1                      (mshr_txsnp_rettosrc_sx1           ),
                 .mshr_txsnp_tracetag_sx1                      (mshr_txsnp_tracetag_sx1           ),
                 .mshr_txsnp_mpam_sx1                          (mshr_txsnp_mpam_sx1               ),
                 .mshr_txsnp_rn_vec_sx1                        (mshr_txsnp_rn_vec_sx1             ),
                 .mshr_txsnp_stash_vec_sx1                     (mshr_txsnp_stash_vec_sx1          ),
                 .mshr_txsnp_stash_opcode_sx1                  (mshr_txsnp_stash_opcode_sx1       ),
                 .mshr_txsnp_stash_lpid_sx1                    (mshr_txsnp_stash_lpid_sx1         ),
                 .mshr_txdat_tgtid_sx2                         (mshr_txdat_tgtid_sx2              ),
                 .mshr_txdat_txnid_sx2                         (mshr_txdat_txnid_sx2              ),
                 .mshr_txdat_opcode_sx2                        (mshr_txdat_opcode_sx2             ),
                 .mshr_txdat_resp_sx2                          (mshr_txdat_resp_sx2               ),
                 .mshr_txdat_resperr_sx2                       (mshr_txdat_resperr_sx2            ),
                 .mshr_txdat_dbid_sx2                          (mshr_txdat_dbid_sx2               ),
                 .mshr_txdat_ccid_sx2                          (mshr_txdat_ccid_sx2               ),
                 .mshr_txdat_tracetag_sx2                      (mshr_txdat_tracetag_sx2           ),
                 .mshr_dbf_rd_tagop_sx1                        (mshr_dbf_rd_tagop_sx1             ),
                 .mshr_dbf_rd_dn_tagop_sx1                     (mshr_dbf_rd_dn_tagop_sx1          ),
                 .mshr_l3_fill_sx1_q                           (mshr_l3_fill_sx1_q                ),
                 .mshr_l3_rnf_sx1_q                            (mshr_l3_rnf_sx1_q                 ),
                 .mshr_l3_seq_retire_sx1_q                     (mshr_l3_seq_retire_sx1_q          ),
                 .mshr_l3_snoopme_sx1_q                        (mshr_l3_snoopme_sx1_q             ),
                 .mshr_l3_stash_nid_sx1_q                      (mshr_l3_stash_nid_sx1_q           ),
                 .mshr_l3_stash_v_sx1_q                        (mshr_l3_stash_v_sx1_q             ),
                 .mshr_stash_pull_issued_sx                    (mshr_stash_pull_issued_sx         ),
                 .mshr_l3_opcode_sx1_q                         (mshr_l3_opcode_sx1_q              ),
                 .mshr_l3_req_en_sx1_q                         (mshr_l3_req_en_sx1_q              ),
                 .mshr_l3_dn_err_sx1_q                         (mshr_l3_dn_err_sx1_q              ),
                 .mshr_l3_alloc_sx1_q                          (mshr_l3_alloc_sx1_q               ),
                 .mshr_l3_entry_idx_sx1_q                      (mshr_l3_entry_idx_sx1_q           ),
                 .mshr_l3_fill_dirty_sx1_q                     (mshr_l3_fill_dirty_sx1_q          )
             );

    hnf_cache_pipeline `HNF_PARAM_INST
                       u_hnf_cache_pipeline(
                           //inputs
                           .clk                                          (CLK                               ),
                           .rst                                          (RST                               ),
                           .sysco_snp_gen_en                             (hnf_sysco_snp_gen_en              ),
                           .pipe_snp_chosen_vec_sx                       (hnf_pipe_snp_chosen_vec_sx        ),
                           .mshr_l3_req_en_sx1_q                         (mshr_l3_req_en_sx1_q & (&notify_reg)),
                           .mshr_l3_dn_err_sx1_q                         (mshr_l3_dn_err_sx1_q              ),
                           .mshr_l3_alloc_sx1_q                          (mshr_l3_alloc_sx1_q               ),
                           .mshr_l3_addr_sx1                             (mshr_l3_addr_sx1                  ),
                           .mshr_l3_entry_idx_sx1_q                      (mshr_l3_entry_idx_sx1_q           ),
                           .mshr_l3_fill_sx1_q                           (mshr_l3_fill_sx1_q                ),
                           .mshr_l3_snoopme_sx1_q                        (mshr_l3_snoopme_sx1_q             ),
                           .mshr_l3_stash_nid_sx1_q                      (mshr_l3_stash_nid_sx1_q           ),
                           .mshr_l3_stash_v_sx1_q                        (mshr_l3_stash_v_sx1_q             ),
                           .mshr_stash_pull_issued_sx                    (mshr_stash_pull_issued_sx         ),
                           .mshr_l3_opcode_sx1_q                         (mshr_l3_opcode_sx1_q              ),
                           .mshr_l3_rnf_sx1_q                            (mshr_l3_rnf_sx1_q                 ),
                           .mshr_l3_fill_dirty_sx1_q                     (mshr_l3_fill_dirty_sx1_q          ),
                           .mshr_l3_seq_retire_sx1_q                     (mshr_l3_seq_retire_sx1_q          ),
                           .loc_rd_clines_q                              (loc_rd_clines_q                   ),
                           .sf_rd_clines_q                               (sf_rd_clines_q                    ),
                           .lru_rd_data_q                                (lru_rd_data_q                     ),
                           .mshr_l3_hazard_valid_sx3_q                   (mshr_l3_hazard_valid_sx3_q        ),
                           .mshr_evict_hazard_sx5                        (mshr_evict_hazard_sx5             ),
                           .pipe_evict_cam_addr_sx4                      (pipe_evict_cam_addr_sx4           ),
                           .pipe_evict_cam_valid_sx4                     (pipe_evict_cam_valid_sx4          ),
                           .pipe_evict_cam_idx_sx4                       (pipe_evict_cam_idx_sx4            ),

                           //outputs
                           .loc_index_q                                  (cpl_loc_index_q                   ),
                           .loc_rd_en_q                                  (cpl_loc_rd_en_q                   ),
                           .loc_wr_ways_q                                (cpl_loc_wr_ways_q                 ),
                           .loc_wr_cline_q                               (cpl_loc_wr_cline_q                ),
                           .sf_index_q                                   (cpl_sf_index_q                    ),
                           .sf_rd_en_q                                   (cpl_sf_rd_en_q                    ),
                           .sf_wr_ways_q                                 (cpl_sf_wr_ways_q                  ),
                           .sf_wr_cline_q                                (cpl_sf_wr_cline_q                 ),
                           .l3_index_q                                   (cpl_l3_index_q                    ),
                           .l3_rd_ways_q                                 (cpl_l3_rd_ways_q                  ),
                           .l3_wr_ways_q                                 (cpl_l3_wr_ways_q                  ),
                           .lru_index_q                                  (cpl_lru_index_q                   ),
                           .lru_rd_en_q                                  (cpl_lru_rd_en_q                   ),
                           .lru_wr_en_q                                  (cpl_lru_wr_en_q                   ),
                           .lru_wr_data_q                                (cpl_lru_wr_data_q                 ),
                           .pipe_mshr_addr_sx5_q                         (pipe_mshr_addr_sx2_q              ),
                           .pipe_mshr_addr_valid_sx5_q                   (pipe_mshr_addr_valid_sx2_q        ),
                           .pipe_mshr_addr_idx_sx5_q                     (pipe_mshr_addr_idx_sx2_q          ),
                           .l3_evict_addr_sx7_q                          (l3_evict_addr_sx7_q               ),
                           .l3_evict_sx7_q                               (l3_evict_sx7_q                    ),
                           .l3_mshr_entry_sx7_q                          (l3_mshr_entry_sx7_q               ),
                           .biq_req_valid_s0_q                           (biq_req_valid_s0_q                ),
                           .biq_req_addr_s0_q                            (biq_req_addr_s0_q                 ),
                           .l3_pipeval_sx7_q                             (l3_pipeval_sx7_q                  ),
                           .l3_opcode_sx7_q                              (l3_opcode_sx7_q                   ),
                           .l3_memrd_sx7_q                               (l3_memrd_sx7_q                    ),
                           .l3_hit_sx7_q                                 (l3_hit_sx7_q                      ),
                           .l3_hit_dirty_sx7_q                           (l3_hit_d_sx7_q                    ),
                           .l3_sfhit_sx7_q                               (l3_sfhit_sx7_q                    ),
                           .l3_rn_absent_sx7_q                           (l3_rn_absent_sx7_q                ),
                           .l3_snpdirect_sx7_q                           (l3_snpdirect_sx7_q                ),
                           .l3_snpbrd_sx7_q                              (l3_snpbrd_sx7_q                   ),
                           .l3_snp_bit_sx7_q                             (l3_snp_bit_sx7_q                  ),
                           .l3_stash_bit_sx7_q                           (l3_stash_bit_sx7_q                ),
                           .l3_replay_sx7_q                              (l3_replay_sx7_q                   ),
                           .l3_mshr_wr_op_sx7_q                          (l3_mshr_wr_op_sx7_q               ),
                           .pipe_dbf_wr_valid_sx9_q                      (pipe_dbf_wr_valid_sx9_q           ),
                           .pipe_dbf_wr_idx_sx9_q                        (pipe_dbf_wr_idx_sx9_q             ),
                           .pipe_dbf_rd_idx_valid_sx6_q                  (pipe_dbf_rd_idx_sx2_valid_q       ),
                           .pipe_dbf_rd_idx_sx6_q                        (pipe_dbf_rd_idx_sx2_q             )
                       );

    hnf_data_buffer `HNF_PARAM_INST
                    u_hnf_data_buffer(
                        //inputs
                        .clk                                          (CLK                               ),
                        .rst                                          (RST                               ),
                        .li_dbf_rxdat_valid_s0                        (li_dbf_rxdat_valid_s0             ),
                        .li_dbf_rxdat_txnid_s0                        (li_dbf_rxdat_txnid_s0             ),
                        .li_dbf_rxdat_opcode_s0                       (li_dbf_rxdat_opcode_s0            ),
                        .li_dbf_rxdat_dataid_s0                       (li_dbf_rxdat_dataid_s0            ),
                        .li_dbf_rxdat_be_s0                           (li_dbf_rxdat_be_s0                ),
                        .li_dbf_rxdat_data_s0                         (li_dbf_rxdat_data_s0              ),
                        .li_dbf_rxdat_poison_s0                       (li_dbf_rxdat_poison_s0            ),
                        .li_dbf_rxdat_tagop_s0                        (li_dbf_rxdat_tagop_s0             ),
                        .li_dbf_rxdat_tag_s0                          (li_dbf_rxdat_tag_s0               ),
                        .li_dbf_rxdat_tu_s0                           (li_dbf_rxdat_tu_s0                ),
                        .mshr_dbf_rd_idx_sx1_q                        (mshr_dbf_rd_idx_sx1_q             ),
                        .mshr_dbf_rd_valid_sx1_q                      (mshr_dbf_rd_valid_sx1_q           ),
                        .mshr_dbf_retired_idx_sx1_q                   (mshr_dbf_retired_idx_sx1_q        ),
                        .mshr_dbf_retired_valid_sx1_q                 (mshr_dbf_retired_valid_sx1_q      ),
                        .mshr_dbf_atm_set_s0                          (mshr_dbf_atm_set_s0),
                        .mshr_dbf_atm_idx_s0                          (mshr_dbf_atm_idx_s0),
                        .mshr_dbf_atm_op_s0                           (mshr_dbf_atm_op_s0),
                        .mshr_dbf_atm_off_s0                          (mshr_dbf_atm_off_s0),
                        .mshr_dbf_atm_len_s0                          (mshr_dbf_atm_len_s0),
                        .mshr_dbf_atm_end_s0                          (mshr_dbf_atm_end_s0),
                        .mshr_dbf_rd_atm_sx1                          (mshr_dbf_rd_atm_sx1),
                        .mshr_dbf_rd_atm_fwd_sx1                          (mshr_dbf_rd_atm_fwd_sx1),
                        .mshr_dbf_rd_atm_be_sx1                       (mshr_dbf_rd_atm_be_sx1),
                        .mshr_dbf_rd_atm_pe_sx1                       (mshr_dbf_rd_atm_pe_sx1),
                        .mshr_dbf_rd_pe_sx1                           (mshr_dbf_rd_pe_sx1),
                        .mshr_dbf_home_fill_idx_sx1_q                 (mshr_dbf_home_fill_idx_sx1_q       ),
                        .mshr_dbf_home_fill_valid_sx1_q               (mshr_dbf_home_fill_valid_sx1_q     ),
                        .mshr_dbf_home_fill_be_sx1_q                  (mshr_dbf_home_fill_be_sx1_q        ),
                        .mshr_dbf_home_fill_pe_sx1_q                  (mshr_dbf_home_fill_pe_sx1_q        ),
                        .pipe_dbf_wr_valid_sx9_q                      (pipe_dbf_wr_valid_sx9_q           ),
                        .pipe_dbf_wr_idx_sx9_q                        (pipe_dbf_wr_idx_sx9_q             ),
                        .pipe_dbf_wr_data_sx9_q                       (l3_rd_data_q                      ),
                        .pipe_dbf_wr_poison_sx9_q                     (l3_rd_poison_q                    ),
                        .pipe_dbf_wr_tagv_sx9_q                       (l3_rd_tagv_q                      ),
                        .pipe_dbf_rd_idx_sx2_q                        (pipe_dbf_rd_idx_sx2_q             ),
                        .pipe_dbf_rd_idx_sx2_valid_q                  (pipe_dbf_rd_idx_sx2_valid_q       ),

                        //outputs
                        .dbf_pipe_rd_data_sx7_q                       (dbf_l3_wr_data_q                  ),
                        .dbf_pipe_rd_poison_sx7_q                     (dbf_l3_wr_poison_q                ),
                        .dbf_pipe_rd_tagv_sx7_q                       (dbf_l3_wr_tagv_q                  ),
                        .dbf_txdat_valid_sx1                          (dbf_txdat_valid_sx1               ),
                        .dbf_txdat_idx_sx1                            (dbf_txdat_idx_sx1                 ),
                        .dbf_txdat_be_sx1                             (dbf_txdat_be_sx1                  ),
                        .dbf_txdat_pe_sx1                             (dbf_txdat_pe_sx1                  ),
                        .dbf_txdat_poison_sx1                         (dbf_txdat_poison_sx1              ),
                        .dbf_txdat_tagv_sx1                           (dbf_txdat_tagv_sx1                ),
                        .dbf_txdat_match_tag_sx1                      (dbf_txdat_match_tag_sx1           ),
                        .dbf_txdat_data_sx1                           (dbf_txdat_data_sx1                ),
                        .dbf_mshr_be_full_sx                          (dbf_mshr_be_full_sx               ),
                        .dbf_mshr_tagmatch_pass_sx                    (dbf_mshr_tagmatch_pass_sx         ),
                        .dbf_mshr_be_full_s0                          (dbf_mshr_be_full_s0               ),
                        .dbf_mshr_tags_full_sx                        (dbf_mshr_tags_full_sx             ),
                        .dbf_mshr_tags_any_sx                         (dbf_mshr_tags_any_sx              ),
                        .dbf_mshr_tags_dirty_sx                       (dbf_mshr_tags_dirty_sx            ),
                        .dbf_mshr_tags_full_s0                        (dbf_mshr_tags_full_s0             )
                    );

    hnf_sf_sram `HNF_PARAM_INST
                u_hnf_sf_sram(
                    //inputs
                    .clk                                          (CLK                               ),
                    .rst                                          (RST                               ),
                    .sf_index_q                                   (sf_index_q                        ),
                    .sf_rd_en_q                                   (sf_rd_en_q                        ),
                    .sf_wr_ways_q                                 (sf_wr_ways_q                      ),
                    .sf_wr_cline_q                                (sf_wr_cline_q                     ),
                    //outputs
                    .sf_rd_clines_q                               (sf_rd_clines_q                    )
                );

    hnf_tag_sram `HNF_PARAM_INST
                 u_hnf_tag_sram(
                     //inputs
                     .clk                                          (CLK                               ),
                     .rst                                          (RST                               ),
                     .loc_index_q                                  (loc_index_q                       ),
                     .loc_rd_en_q                                  (loc_rd_en_q                       ),
                     .loc_wr_ways_q                                (loc_wr_ways_q                     ),
                     .loc_wr_cline_q                               (loc_wr_cline_q                    ),
                     //outputs
                     .loc_rd_clines_q                              (loc_rd_clines_q                   )
                 );

    hnf_lru_sram `HNF_PARAM_INST
                 u_hnf_lru_sram(
                     //inputs
                     .clk                                          (CLK                               ),
                     .rst                                          (RST                               ),
                     .lru_index_q                                  (lru_index_q                       ),
                     .lru_rd_en_q                                  (lru_rd_en_q                       ),
                     .lru_wr_en_q                                  (lru_wr_en_q                       ),
                     .lru_wr_data_q                                (lru_wr_data_q                     ),
                     //outputs
                     .lru_rd_data_q                                (lru_rd_data_q                     )
                 );

    hnf_data_sram `HNF_PARAM_INST
                  u_hnf_data_sram(
                      //inputs
                      .clk                                          (CLK                               ),
                      .rst                                          (RST                               ),
                      .l3_index_q                                   (l3_index_q                        ),
                      .l3_rd_ways_q                                 (l3_rd_ways_q                      ),
                      .l3_wr_data_q                                 (l3_wr_data_q                      ),
                      .l3_wr_poison_q                               (l3_wr_poison_q                    ),
                      .l3_wr_tagv_q                                 (l3_wr_tagv_q                      ),
                      .l3_wr_ways_q                                 (l3_wr_ways_q                      ),
                      //outputs
                      .l3_rd_data_q                                 (l3_rd_data_q                      ),
                      .l3_rd_poison_q                               (l3_rd_poison_q                    ),
                      .l3_rd_tagv_q                                 (l3_rd_tagv_q                      )
                  );

    // SS16.2.6 (p.16-476): BROADCASTMTE is asserted -- this Home carries MTE to its Subordinate.
    assign l3_tags_full_sx7_q  = opennoc_hnf_pkg::hnf_tagv_full(l3_rd_tagv_q);
    assign l3_tags_dirty_sx7_q = l3_rd_tagv_q.dirty;

    hnf_mem_ctl `HNF_PARAM_INST
                u_hnf_mem_ctl(
                    //inputs
                    .clk                                          (CLK                               ),
                    .rst                                          (RST                               ),
                    //ouputs
                    .sf_index_q                                   (sf_index_q                        ),
                    .sf_rd_en_q                                   (sf_rd_en_q                        ),
                    .sf_wr_ways_q                                 (sf_wr_ways_q                      ),
                    .sf_wr_cline_q                                (sf_wr_cline_q                     ),
                    .loc_index_q                                  (loc_index_q                       ),
                    .loc_rd_en_q                                  (loc_rd_en_q                       ),
                    .loc_wr_ways_q                                (loc_wr_ways_q                     ),
                    .loc_wr_cline_q                               (loc_wr_cline_q                    ),
                    .lru_index_q                                  (lru_index_q                       ),
                    .lru_rd_en_q                                  (lru_rd_en_q                       ),
                    .lru_wr_en_q                                  (lru_wr_en_q                       ),
                    .lru_wr_data_q                                (lru_wr_data_q                     ),
                    .l3_index_q                                   (l3_index_q                        ),
                    .l3_rd_ways_q                                 (l3_rd_ways_q                      ),
                    .l3_wr_data_q                                 (l3_wr_data_q                      ),
                    .l3_wr_poison_q                               (l3_wr_poison_q                    ),
                    .l3_wr_tagv_q                                 (l3_wr_tagv_q                      ),
                    .l3_wr_ways_q                                 (l3_wr_ways_q                      ),
                    .notify_reg                                   (notify_reg                        ),
`ifdef tb_hnf
                    .dbg_l3_valid_q                               (dbg_l3_valid_q                    ),
                    .dbg_l3_index_q                               (dbg_l3_index_q                    ),
                    .dbg_l3_rd_ways_q                             (dbg_l3_rd_ways_q                  ),
                    .dbg_l3_wr_data_q                             (dbg_l3_wr_data_q                  ),
                    .dbg_l3_wr_ways_q                             (dbg_l3_wr_ways_q                  ),
                    .dbg_loc_valid_q                              (dbg_loc_valid_q                   ),
                    .dbg_loc_index_q                              (dbg_loc_index_q                   ),
                    .dbg_loc_rd_en_q                              (dbg_loc_rd_en_q                   ),
                    .dbg_loc_wr_ways_q                            (dbg_loc_wr_ways_q                 ),
                    .dbg_loc_wr_cline_q                           (dbg_loc_wr_cline_q                ),
                    .dbg_sf_valid_q                               (dbg_sf_valid_q                    ),
                    .dbg_sf_index_q                               (dbg_sf_index_q                    ),
                    .dbg_sf_rd_en_q                               (dbg_sf_rd_en_q                    ),
                    .dbg_sf_wr_ways_q                             (dbg_sf_wr_ways_q                  ),
                    .dbg_sf_wr_cline_q                            (dbg_sf_wr_cline_q                 ),
                    .dbg_lru_valid_q                              (dbg_lru_valid_q                   ),
                    .dbg_lru_index_q                              (dbg_lru_index_q                   ),
                    .dbg_lru_rd_en_q                              (dbg_lru_rd_en_q                   ),
                    .dbg_lru_wr_en_q                              (dbg_lru_wr_en_q                   ),
                    .dbg_lru_wr_data_q                            (dbg_lru_wr_data_q                 ),
                    .dbg_l3_rd_data_q                             (dbg_l3_rd_data_q                  ),
                    .dbg_lru_rd_data_q                            (dbg_lru_rd_data_q                 ),
                    .dbg_loc_rd_clines_q                          (dbg_loc_rd_clines_q               ),
                    .dbg_sf_rd_clines_q                           (dbg_sf_rd_clines_q                ),
                    .loc_rd_clines_q                              (loc_rd_clines_q                   ),
                    .sf_rd_clines_q                               (sf_rd_clines_q                    ),
                    .l3_rd_data_q                                 (l3_rd_data_q                      ),
                    .lru_rd_data_q                                (lru_rd_data_q                     ),
`endif
                    .cpl_l3_index_q                               (cpl_l3_index_q                    ),
                    .cpl_l3_rd_ways_q                             (cpl_l3_rd_ways_q                  ),
                    .dbf_l3_wr_data_q                             (dbf_l3_wr_data_q                  ),
                    .dbf_l3_wr_poison_q                           (dbf_l3_wr_poison_q                ),
                    .dbf_l3_wr_tagv_q                             (dbf_l3_wr_tagv_q                  ),
                    .cpl_l3_wr_ways_q                             (cpl_l3_wr_ways_q                  ),
                    .cpl_loc_index_q                              (cpl_loc_index_q                   ),
                    .cpl_loc_rd_en_q                              (cpl_loc_rd_en_q                   ),
                    .cpl_loc_wr_ways_q                            (cpl_loc_wr_ways_q                 ),
                    .cpl_loc_wr_cline_q                           (cpl_loc_wr_cline_q                ),
                    .cpl_sf_index_q                               (cpl_sf_index_q                    ),
                    .cpl_sf_rd_en_q                               (cpl_sf_rd_en_q                    ),
                    .cpl_sf_wr_ways_q                             (cpl_sf_wr_ways_q                  ),
                    .cpl_sf_wr_cline_q                            (cpl_sf_wr_cline_q                 ),
                    .cpl_lru_index_q                              (cpl_lru_index_q                   ),
                    .cpl_lru_rd_en_q                              (cpl_lru_rd_en_q                   ),
                    .cpl_lru_wr_en_q                              (cpl_lru_wr_en_q                   ),
                    .cpl_lru_wr_data_q                            (cpl_lru_wr_data_q                 )
                );

    // The MSHR entry index and the QoS pool sizes are derived from the count rather than
    // declared beside it, so a stale paired override, or a count the pool arithmetic is not
    // exact for, is refused here instead of truncating an index silently.
    `CHECK_DERIVED_WIDTH(hnf, HNF_MSHR_ENTRIES_NUM_PARAM, HNF_MSHR_ENTRIES_WIDTH_PARAM, entries)
    `CHECK_DERIVED_WIDTH(hnf, HNF_MSHR_EXCL_RN_NUM_PARAM, HNF_MSHR_EXCL_RN_WIDTH_PARAM, monitors)
    if ((HNF_MSHR_ENTRIES_NUM_PARAM < 16) || ((HNF_MSHR_ENTRIES_NUM_PARAM % 16) != 0))
        $fatal(1, "hnf: HNF_MSHR_ENTRIES_NUM_PARAM=%0d -- the QoS pools take 1/16, 3/16 and 1/4 of the MSHR and the Low pool the rest less the one Seq entry, so the count must be a multiple of 16.",
               HNF_MSHR_ENTRIES_NUM_PARAM);

    // A node's optional-field widths and chie_pkg's layout are one declaration; this
    // refuses a build where they disagree rather than silently shifting every field.
    chie_flit_opt_check #(
        .REQ_RSVDC_WIDTH (CHIE_REQ_RSVDC_WIDTH_PARAM),
        .DAT_RSVDC_WIDTH (CHIE_DAT_RSVDC_WIDTH_PARAM),
        .MPAM_WIDTH      (CHIE_MPAM_WIDTH_PARAM)
    ) u_chie_flit_opt_check ();

endmodule
