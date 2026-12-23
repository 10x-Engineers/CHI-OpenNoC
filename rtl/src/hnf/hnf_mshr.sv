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
*    Jianhong Zhang <zhangjianhong@bosc.ac.cn>
*    Ziqing Li <liziqing@bosc.ac.cn>
*    Jianxing Wang <wangjianxing@bosc.ac.cn>
*    Li Zhao <lizhao@bosc.ac.cn>
*/

`include "hnf_defines.svh"
`include "hnf_param.svh"

module hnf_mshr `HNF_PARAM
    (
    //inputs
    input  wire                                clk,
    input  wire                                rst,
    input  wire [HNF_MSHR_RNF_NUM_PARAM-1:0]   sysco_snp_gen_en,
    input  wire                                bcast_cmo,
    input  wire                                bcast_persist,
    input  wire                                bcast_atomic,
    input  wire                                li_mshr_rxreq_valid_s0,
    input  wire                                li_mshr_rxreq_seq_s0,
    input  wire                                li_mshr_rxreq_snpq_s0,
    input  wire [`RNF_WIDTH-1:0]               snpq_req_rn_s0,
    input  wire [3:0]                          li_mshr_rxreq_qos_s0,
    input  wire [chie_pkg::NID_WIDTH-1:0]      li_mshr_rxreq_srcid_s0,
    input  wire [11:0]                         li_mshr_rxreq_txnid_s0,
    input  chie_pkg::req_opcode_e              li_mshr_rxreq_opcode_s0,
    input  wire                                li_mshr_rxreq_stash_sep_s0,
    input  chie_pkg::size_e                    li_mshr_rxreq_size_s0,
    input  wire [chie_pkg::REQ_ADDR_WIDTH-1:0] li_mshr_rxreq_addr_s0,
    input  wire                                li_mshr_rxreq_ns_s0,
    input  wire                                li_mshr_rxreq_allowretry_s0,
    input  chie_pkg::order_e                   li_mshr_rxreq_order_s0,
    input  wire [3:0]                          li_mshr_rxreq_pcrdtype_s0,
    input  chie_pkg::memattr_s                 li_mshr_rxreq_memattr_s0,
    input  wire [7:0]                          li_mshr_rxreq_lpid_s0,
    input  wire [1:0]                          li_mshr_rxreq_tagop_s0,
    input  wire                                li_mshr_rxreq_excl_s0,
    input  wire                                li_mshr_rxreq_endian_s0,
    input  wire [chie_pkg::NID_WIDTH-1:0]      li_mshr_rxreq_stashnid_s0,
    input  wire                                li_mshr_rxreq_stashnidvalid_s0,
    input  wire [4:0]                          li_mshr_rxreq_stashlpid_s0,
    input  wire                                li_mshr_rxreq_stashlpidvalid_s0,
    input  wire                                li_mshr_rxreq_expcompack_s0,
    input  wire                                li_mshr_rxreq_tracetag_s0,
    input  chie_pkg::mpam_s                    li_mshr_rxreq_mpam_s0,
    input  chie_pkg::req_rsvdc_t               li_mshr_rxreq_rsvdc_s0,
    input  wire                                txrsp_mshr_retryack_won_s1,
    input  wire                                txrsp_mshr_pcrdgnt_won_s2,
    input  wire                                txreq_mshr_bypass_won_s1,
    input  wire                                txrsp_mshr_bypass_won_s1,
    input  wire [chie_pkg::REQ_ADDR_WIDTH-1:0] pipe_mshr_addr_sx2_q,
    input  wire                                pipe_mshr_addr_valid_sx2_q,
    input  wire [`MSHR_ENTRIES_WIDTH-1:0]      pipe_mshr_addr_idx_sx2_q,
    input  wire [chie_pkg::REQ_ADDR_WIDTH-1:`CACHE_BLOCK_OFFSET] pipe_evict_cam_addr_sx4,
    input  wire                                pipe_evict_cam_valid_sx4,
    input  wire [`MSHR_ENTRIES_WIDTH-1:0]      pipe_evict_cam_idx_sx4,
    output wire                                mshr_evict_hazard_sx5,
    input  wire [`MSHR_ENTRIES_WIDTH-1:0]      l3_mshr_entry_sx7_q,
    input  wire                                l3_evict_sx7_q,
    input  wire                                l3_tags_full_sx7_q,
    input  wire                                l3_tags_dirty_sx7_q,
    input  wire [chie_pkg::REQ_ADDR_WIDTH-1:0] l3_evict_addr_sx7_q,
    input  wire                                li_mshr_rxdat_valid_s0,
    input  wire [11:0]                         li_mshr_rxdat_txnid_s0,
    input  wire [chie_pkg::NID_WIDTH-1:0]      li_mshr_rxdat_srcid_s0,
    input  wire [11:0]                         li_mshr_rxdat_dbid_s0,
    input  chie_pkg::dat_opcode_e              li_mshr_rxdat_opcode_s0,
    input  chie_pkg::resp_state_e              li_mshr_rxdat_resp_s0,
    input  chie_pkg::resp_err_e                li_mshr_rxdat_resperr_s0,
    input  wire [3:0]                          li_mshr_rxdat_fwdstate_s0,
    input  wire [1:0]                          li_mshr_rxdat_dataid_s0,
    input  wire                                li_mshr_rxdat_tracetag_s0,
    input  wire                                li_mshr_rxrsp_valid_s0,
    input  wire [chie_pkg::NID_WIDTH-1:0]      li_mshr_rxrsp_srcid_s0,
    input  wire [11:0]                         li_mshr_rxrsp_txnid_s0,
    input  chie_pkg::rsp_opcode_e              li_mshr_rxrsp_opcode_s0,
    input  chie_pkg::resp_state_e              li_mshr_rxrsp_resp_s0,
    input  chie_pkg::resp_err_e                li_mshr_rxrsp_resperr_s0,
    input  wire [2:0]                          li_mshr_rxrsp_fwdstate_s0,
    input  wire [11:0]                         li_mshr_rxrsp_dbid_s0,
    input  wire [3:0]                          li_mshr_rxrsp_pcrdtype_s0,
    input  wire                                li_mshr_rxrsp_tracetag_s0,
    input  wire                                txreq_mshr_won_sx1,
    input  wire                                txrsp_mshr_won_sx1,
    input  wire                                txsnp_mshr_busy_sx1,
    input  wire                                txdat_mshr_busy_sx,
    input  wire [`MSHR_ENTRIES_WIDTH-1:0]      txdat_mshr_rd_idx_sx2,
    input  wire                                txdat_mshr_rd_to_rn_sx2,
    input  wire                                txdat_mshr_rd_sent_sx2,
    input  wire                                txdat_mshr_clr_dbf_busy_valid_sx3,
    input  wire [`MSHR_ENTRIES_NUM-1:0]        dbf_mshr_be_full_sx,
    input  wire [`MSHR_ENTRIES_NUM-1:0]        dbf_mshr_tagmatch_pass_sx,
    input  wire                                dbf_mshr_be_full_s0,
    input  wire [`MSHR_ENTRIES_NUM-1:0]        dbf_mshr_tags_full_sx,
    input  wire [`MSHR_ENTRIES_NUM-1:0]        dbf_mshr_tags_any_sx,
    input  wire [`MSHR_ENTRIES_NUM-1:0]        dbf_mshr_tags_dirty_sx,
    input  wire                                dbf_mshr_tags_full_s0,
    input  wire [`MSHR_ENTRIES_WIDTH-1:0]      txdat_mshr_clr_dbf_busy_idx_sx3,
    input  chie_pkg::req_opcode_e              l3_opcode_sx7_q,
    input  wire                                l3_memrd_sx7_q,
    input  wire                                l3_hit_sx7_q,
    input  wire                                l3_sfhit_sx7_q,
    input  wire                                l3_rn_absent_sx7_q,
    input  wire                                l3_pipeval_sx7_q,
    input  wire                                l3_mshr_wr_op_sx7_q,
    input  wire                                l3_snpdirect_sx7_q,
    input  wire                                l3_snpbrd_sx7_q,
    input  wire [HNF_MSHR_RNF_NUM_PARAM-1:0]   l3_snp_bit_sx7_q,
    input  wire [HNF_MSHR_RNF_NUM_PARAM-1:0]   l3_stash_bit_sx7_q,
    input  wire                                l3_replay_sx7_q,
    input  wire                                l3_hit_d_sx7_q,

    //outputs
    output wire                                mshr_txrsp_bypass_valid_s1,
    output wire [3:0]                          mshr_txrsp_bypass_qos_s1,
    output wire [chie_pkg::NID_WIDTH-1:0]      mshr_txrsp_bypass_tgtid_s1,
    output wire [11:0]                         mshr_txrsp_bypass_txnid_s1,
    output chie_pkg::rsp_opcode_e              mshr_txrsp_bypass_opcode_s1,
    output chie_pkg::resp_err_e                mshr_txrsp_bypass_resperr_s1,
    output wire [11:0]                         mshr_txrsp_bypass_dbid_s1,
    output wire                                mshr_txrsp_bypass_tracetag_s1,
    output wire                                mshr_txreq_bypass_valid_s1,
    output wire [3:0]                          mshr_txreq_bypass_qos_s1,
    output wire [11:0]                         mshr_txreq_bypass_txnid_s1,
    output wire [chie_pkg::NID_WIDTH-1:0]      mshr_txreq_bypass_returnnid_s1,
    output wire [12-1:0]                       mshr_txreq_bypass_returntxnid_s1,
    output chie_pkg::req_opcode_e              mshr_txreq_bypass_opcode_s1,
    output wire [1:0]                          mshr_txreq_bypass_tagop_s1,
    output wire [7:0]                          mshr_txreq_bypass_taggroupid_s1,
    output chie_pkg::size_e                    mshr_txreq_bypass_size_s1,
    output wire [chie_pkg::REQ_ADDR_WIDTH-1:0] mshr_txreq_bypass_addr_s1,
    output wire                                mshr_txreq_bypass_ns_s1,
    output wire                                mshr_txreq_bypass_allowretry_s1,
    output chie_pkg::order_e                   mshr_txreq_bypass_order_s1,
    output wire [3:0]                          mshr_txreq_bypass_pcrdtype_s1,
    output chie_pkg::memattr_s                 mshr_txreq_bypass_memattr_s1,
    output wire                                mshr_txreq_bypass_dodwt_s1,
    output wire                                mshr_txreq_bypass_tracetag_s1,
    output chie_pkg::mpam_s                    mshr_txreq_bypass_mpam_s1,
    output chie_pkg::req_rsvdc_t               mshr_txreq_bypass_rsvdc_s1,
    output wire                                qos_txrsp_retryack_valid_s1,
    output wire [3:0]                          qos_txrsp_retryack_qos_s1,
    output wire [chie_pkg::NID_WIDTH-1:0]      qos_txrsp_retryack_tgtid_s1,
    output wire [11:0]                         qos_txrsp_retryack_txnid_s1,
    output wire [3:0]                          qos_txrsp_retryack_pcrdtype_s1,
    output wire                                qos_txrsp_retryack_tracetag_s1,
    output wire                                qos_txrsp_pcrdgnt_valid_s2,
    output wire [3:0]                          qos_txrsp_pcrdgnt_qos_s2,
    output wire [chie_pkg::NID_WIDTH-1:0]      qos_txrsp_pcrdgnt_tgtid_s2,
    output wire [3:0]                          qos_txrsp_pcrdgnt_pcrdtype_s2,
    output wire                                rxreq_retry_enable_s0,
    output wire                                qos_seq_pool_full_s0_q,
    output wire                                snpq_rsp_valid,
    output wire                                snpq_rsp_sent,
    output chie_pkg::resp_state_e              snpq_rsp_resp,
    output chie_pkg::resp_err_e                snpq_rsp_resperr,
    output wire                                qos_active_sx,
    output wire [chie_pkg::SNP_ADDR_WIDTH-1:0] mshr_txsnp_addr_sx1,
    output wire [chie_pkg::REQ_ADDR_WIDTH-1:0] mshr_txreq_addr_sx1,
    output wire                                mshr_l3_hazard_valid_sx3_q,
    output wire [chie_pkg::REQ_ADDR_WIDTH-1:0] mshr_l3_addr_sx1,
    output wire [`MSHR_ENTRIES_WIDTH-1:0]      mshr_dbf_rd_idx_sx1_q,
    output wire                                mshr_dbf_rd_valid_sx1_q,
    output wire                                mshr_dbf_rd_to_rn_sx1_q,
    output wire                                   mshr_dbf_atm_set_s0,
    output wire [`MSHR_ENTRIES_WIDTH-1:0]         mshr_dbf_atm_idx_s0,
    output chie_pkg::req_opcode_e                 mshr_dbf_atm_op_s0,
    output wire [5:0]                             mshr_dbf_atm_off_s0,
    output wire [6:0]                             mshr_dbf_atm_len_s0,
    output wire                                   mshr_dbf_atm_end_s0,
    output wire                                   mshr_dbf_rd_atm_sx1,
    output wire                                   mshr_dbf_rd_atm_fwd_sx1,
    output wire [`CACHE_BE_WIDTH-1:0]             mshr_dbf_rd_atm_be_sx1,
    output wire [`HNF_PKTS-1:0]                   mshr_dbf_rd_atm_pe_sx1,
    output wire [`HNF_PKTS-1:0]                   mshr_dbf_rd_pe_sx1    ,
    output wire [`MSHR_ENTRIES_WIDTH-1:0]      mshr_dbf_home_fill_idx_sx1_q,
    output wire                                mshr_dbf_home_fill_valid_sx1_q,
    output wire [`CACHE_BE_WIDTH-1:0]          mshr_dbf_home_fill_be_sx1_q,
    output wire [`HNF_PKTS-1:0]                mshr_dbf_home_fill_pe_sx1_q,
    output wire [`MSHR_ENTRIES_WIDTH-1:0]      mshr_dbf_retired_idx_sx1_q,
    output wire                                mshr_dbf_retired_valid_sx1_q,
    output wire                                mshr_txreq_valid_sx1_q,
    output wire [3:0]                          mshr_txreq_qos_sx1,
    output wire [11:0]                         mshr_txreq_txnid_sx1_q,
    output wire [chie_pkg::NID_WIDTH-1:0]      mshr_txreq_returnnid_sx1,
    output wire [12-1:0]                       mshr_txreq_returntxnid_sx1,
    output chie_pkg::req_opcode_e              mshr_txreq_opcode_sx1,
    output wire [1:0]                          mshr_txreq_tagop_sx1,
    output wire [7:0]                          mshr_txreq_taggroupid_sx1,
    output chie_pkg::size_e                    mshr_txreq_size_sx1,
    output wire                                mshr_txreq_ns_sx1,
    output wire                                mshr_txreq_allowretry_sx1,
    output chie_pkg::order_e                   mshr_txreq_order_sx1,
    output wire [3:0]                          mshr_txreq_pcrdtype_sx1,
    output wire [HNF_MSHR_RNF_NUM_PARAM-1:0]   mshr_snp_outstanding_sx,
    output chie_pkg::memattr_s                 mshr_txreq_memattr_sx1,
    output wire                                mshr_txreq_dodwt_sx1,
    output wire                                mshr_txreq_tracetag_sx1,
    output wire                                mshr_txreq_endian_sx1  ,
    output chie_pkg::mpam_s                    mshr_txreq_mpam_sx1,
    output chie_pkg::req_rsvdc_t               mshr_txreq_rsvdc_sx1,
    output wire                                mshr_txrsp_valid_sx1_q,
    output wire [3:0]                          mshr_txrsp_qos_sx1,
    output wire [chie_pkg::NID_WIDTH-1:0]      mshr_txrsp_tgtid_sx1,
    output wire [11:0]                         mshr_txrsp_txnid_sx1_q,
    output chie_pkg::rsp_opcode_e              mshr_txrsp_opcode_sx1,
    output chie_pkg::resp_err_e                mshr_txrsp_resperr_sx1,
    output chie_pkg::resp_state_e              mshr_txrsp_resp_sx1,
    output wire [11:0]                         mshr_txrsp_dbid_sx1,
    output wire                                mshr_txrsp_tracetag_sx1,
    output wire                                mshr_txsnp_valid_sx1_q,
    output wire [3:0]                          mshr_txsnp_qos_sx1,
    output wire [11:0]                         mshr_txsnp_txnid_sx1_q,
    output wire [chie_pkg::NID_WIDTH-1:0]      mshr_txsnp_fwdnid_sx1,
    output wire [11:0]                         mshr_txsnp_fwdtxnid_sx1,
    output chie_pkg::snp_opcode_e              mshr_txsnp_opcode_sx1,
    output wire                                mshr_txsnp_ns_sx1,
    output wire                                mshr_txsnp_rettosrc_sx1,
    output wire                                mshr_txsnp_tracetag_sx1,
    output chie_pkg::mpam_s                    mshr_txsnp_mpam_sx1,
    output wire [HNF_MSHR_RNF_NUM_PARAM-1:0]   mshr_txsnp_rn_vec_sx1,
    output wire [HNF_MSHR_RNF_NUM_PARAM-1:0]   mshr_txsnp_stash_vec_sx1,
    output chie_pkg::snp_opcode_e              mshr_txsnp_stash_opcode_sx1,
    output wire [5:0]                          mshr_txsnp_stash_lpid_sx1,
    output wire [chie_pkg::NID_WIDTH-1:0]      mshr_txdat_tgtid_sx2,
    output wire [11:0]                         mshr_txdat_txnid_sx2,
    output chie_pkg::dat_opcode_e              mshr_txdat_opcode_sx2,
    output chie_pkg::resp_state_e              mshr_txdat_resp_sx2,
    output chie_pkg::resp_err_e                mshr_txdat_resperr_sx2,
    output wire [11:0]                         mshr_txdat_dbid_sx2,
    output wire [1:0]                          mshr_txdat_ccid_sx2,
    output wire                                mshr_txdat_tracetag_sx2,
    output wire [1:0]                          mshr_dbf_rd_tagop_sx1,
    output wire [1:0]                          mshr_dbf_rd_dn_tagop_sx1,
    output wire                                mshr_l3_fill_sx1_q,
    output wire [CHIE_NID_WIDTH_PARAM-1:0]     mshr_l3_rnf_sx1_q,
    output wire                                mshr_l3_seq_retire_sx1_q,
    output chie_pkg::req_opcode_e              mshr_l3_opcode_sx1_q,
    output wire                                mshr_l3_snoopme_sx1_q,
    output wire [chie_pkg::NID_WIDTH-1:0]      mshr_l3_stash_nid_sx1_q,
    output wire                                mshr_l3_stash_v_sx1_q,
    output wire [`MSHR_ENTRIES_NUM-1:0]        mshr_stash_pull_issued_sx,
    output wire                                mshr_l3_req_en_sx1_q,
    output wire                                mshr_l3_dn_err_sx1_q,
    output wire                                mshr_l3_alloc_sx1_q,
    output wire [`MSHR_ENTRIES_WIDTH-1:0]      mshr_l3_entry_idx_sx1_q,
    output wire                                mshr_l3_fill_dirty_sx1_q
    );

    //wires
    wire [`MSHR_ENTRIES_WIDTH-1:0] mshr_entry_idx_alloc_s0;
    wire [`MSHR_ENTRIES_WIDTH-1:0] mshr_entry_idx_alloc_s1_q;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_entry_alloc_s1_q;
    wire                           mshr_alloc_en_s0;
    wire                           mshr_alloc_en_s1_q;
    wire                           rxreq_cam_hazard_s1_q;
    wire                           mshr_dn_line_hold_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   rxreq_cam_hazard_entry_s1_q;
    wire                           excl_pass_s1;
    wire                           excl_fail_s1;
    wire                           excl_store_fail_s0;
    wire                           excl_seq_other_rn_s0;
    // The request the MSHR and bypass stages service; the monitor and QoS stages
    // see the one the Requester sent.
    chie_pkg::req_opcode_e         req_opcode_serviced_s0;
    wire                           req_excl_noexok_s0;
    wire                           req_wrzero_s0;
    wire                           req_cw_s0;
    wire                           req_wr_ptl_s0;
    wire                           req_persist_s0;
    wire                           req_persist_rsp_s0;
    chie_pkg::req_opcode_e         req_dn_cmo_op_s0;
    wire                           req_dn_cmo_s0;
    wire                           req_cw_merge_s0;
    wire                           req_atm_fwd_s0;
    chie_pkg::req_opcode_e         req_opcode_as_s0;
    wire                           req_l3_alloc_s0;
    wire                           req_rdshared_s0;
    wire                           req_prefunq_s0;
    wire                           req_atomic_s0;
    wire                           req_atomic_rd_s0;
    wire                           req_excl_s0;
    wire                           req_snoopme_s0;
    chie_pkg::snp_opcode_e         req_stash_snpcode_s0;
    wire                           req_stash_s0;
    wire                           req_stash_wr_tgt_s0;

    assign req_opcode_as_s0       = opennoc_hnf_pkg::hnf_serviced_as(li_mshr_rxreq_opcode_s0,
                                                                     req_excl_s0,
                                                                     excl_store_fail_s0,
                                                                     excl_seq_other_rn_s0);
    // SS16.3.2 (p.16-479): "atomic operation execution can be supported at any point within
    // an interconnect, including passing an Atomic transaction downstream". With
    // BROADCASTATOMIC asserted a Non-cacheable one -- Non-snoopable, so it owes no snoop
    // (Table 4-21 p.4-188) -- goes to the Subordinate, serviced as the WriteNoSnpPtl that
    // carries its operand; a cacheable one is still executed in the L3. A Match is kept here.
    assign req_atm_fwd_s0         = req_atomic_s0 & bcast_atomic & ~li_mshr_rxreq_memattr_s0[2] &
                                    (li_mshr_rxreq_tagop_s0 == chie_pkg::TAGOP_INVALID);
    assign req_opcode_serviced_s0 = req_atm_fwd_s0 ? chie_pkg::REQ_WRITENOSNPPTL : req_opcode_as_s0;
    // Table 7-1 (SS7.1.1 p.7-295) keys on the request as sent, not on the one
    // hnf_serviced_as() folds it to -- which is what every consumer below this
    // point sees.
    assign req_stash_snpcode_s0   = opennoc_hnf_pkg::hnf_stash_snp_of(li_mshr_rxreq_opcode_s0, li_mshr_rxreq_tagop_s0);
    assign req_stash_s0           = opennoc_hnf_pkg::hnf_stash_req(li_mshr_rxreq_opcode_s0);
    assign req_excl_noexok_s0     = opennoc_hnf_pkg::hnf_excl_no_exok(li_mshr_rxreq_opcode_s0);
    assign req_wrzero_s0          = chie_pkg::write_zero(li_mshr_rxreq_opcode_s0);
    assign req_cw_s0              = chie_pkg::combined_write(li_mshr_rxreq_opcode_s0);
    assign req_wr_ptl_s0          = opennoc_hnf_pkg::hnf_write_partial(li_mshr_rxreq_opcode_s0);
    assign req_persist_s0         = opennoc_hnf_pkg::hnf_persist_cmo(li_mshr_rxreq_opcode_s0);
    assign req_dn_cmo_op_s0       = opennoc_hnf_pkg::hnf_dn_cmo_of(li_mshr_rxreq_opcode_s0, bcast_cmo, bcast_persist);
    assign req_dn_cmo_s0          = (req_dn_cmo_op_s0 != chie_pkg::REQ_REQLCRDRETURN);
    // SS16.2.2 (p.16-475): a Combined Write leaves this Home as one -- its write leg and its
    // CMO leg in a single WriteNoSnp Combined Write -- only with BROADCASTCACHEMAINTENANCE asserted.
    assign req_cw_merge_s0        = req_cw_s0 & bcast_cmo & req_dn_cmo_s0;
    // SS2.6.2 step 6 (p.2-102): a persistent CMO passed on as CleanSharedPersistSep, alone
    // or as a Combined Write, names the Requester as ReturnNID, so the Subordinate sends it
    // the Persist and this Home owes only the Comp or CompCMO.
    assign req_persist_rsp_s0     = chie_pkg::persist_response(li_mshr_rxreq_opcode_s0) &
                                    (req_dn_cmo_op_s0 != chie_pkg::REQ_CLEANSHAREDPERSISTSEP) &
                                    ~(req_cw_merge_s0 & (req_dn_cmo_op_s0 == chie_pkg::REQ_CLEANSHAREDPERSIST));
    assign req_rdshared_s0        = opennoc_hnf_pkg::hnf_read_shared(li_mshr_rxreq_opcode_s0);
    assign req_prefunq_s0         = opennoc_hnf_pkg::hnf_read_prefer_unique(li_mshr_rxreq_opcode_s0);
    assign req_atomic_s0          = chie_pkg::atomic_req(li_mshr_rxreq_opcode_s0);
    assign req_atomic_rd_s0       = chie_pkg::atomic_returns_data(li_mshr_rxreq_opcode_s0);
    // SS13.10.31 (p.13-433) scopes SnoopMe to the Atomics, where Table 13-6 (p.13-410)
    // has it displace Excl on the shared REQ bit. Split here so no consumer downstream
    // reads one as the other: SS6.3 (p.6-286) names no Atomic as an Exclusive access,
    // and Table 13-28 (p.13-433, MUST) makes the same bit an obligation to snoop the
    // Requester instead.
    assign req_excl_s0            = li_mshr_rxreq_excl_s0 & ~req_atomic_s0;
    assign req_snoopme_s0         = li_mshr_rxreq_excl_s0 &  req_atomic_s0;
    // The Allocate hint as the L3 may act on it, which Sec 2.9.3 (p.2-128) leaves free:
    // "it is permitted to not allocate the transaction". Sec 2.10.3 (p.2-135, MUST)
    // makes a deasserted byte enable one that "must not be updated in memory or
    // cache", and hnf_sram_mask.sv has one write mask bit per way and none per byte --
    // so a partial line cannot go in the array. A write carrying a persistent CMO
    // cannot either: Sec 4.2.2 (p.4-171, MUST) has a Home that is not the Point of
    // Persistence "send the request downstream", which a line parked in the L3 would
    // outlive. Nor can any Combined Write: Sec 4.2.4 makes it behave as the write
    // followed by the CMO, and Sec 4.2.2's CleanShared and CleanInvalid complete only
    // once "any Dirty copy is written back to memory" -- which a Dirty L3 fill is not.
    // An Atomic takes the allocating arm whatever the hint says: SS4.2.5 (p.4-187,
    // MUST) makes the returned value "the original value at the addressed location",
    // so the Home has to hold the line to read it, operate on it and keep the result.
    // Sec 2.9.3 (p.2-128) leaves that free -- Allocate is a hint either way.
    // A Stash request without a target allocates whatever the hint says, because SS7.4.2
    // (p.7-299) recommends it -- "it is recommended that he Home prefetches and allocates
    // the cache line in the system cache". A stash write with a target does not allocate:
    // its Data Pull is a Read of the line (SS7.1.1 p.7-295), and a fill of the same entry
    // may evict a Dirty line, whose address then takes the entry's place in the address
    // buffer. The pull waits for the write's own completion, so it reads memory.
    assign req_stash_wr_tgt_s0    = req_stash_s0 & li_mshr_rxreq_stashnidvalid_s0 & ~opennoc_hnf_pkg::hnf_stash_dataless(li_mshr_rxreq_opcode_s0);
    assign req_l3_alloc_s0        = (li_mshr_rxreq_memattr_s0[3] | (req_atomic_s0 & ~req_atm_fwd_s0) | req_stash_s0) & ~req_wr_ptl_s0 & ~req_persist_s0 & ~req_cw_s0 &
                                    ~req_stash_wr_tgt_s0 &
                                    ~opennoc_hnf_pkg::hnf_l3_alloc_declined(req_opcode_serviced_s0, req_stash_s0, li_mshr_rxreq_tagop_s0);
    wire [`MSHR_ENTRIES_NUM-1:0]   pipe_cam_hazard_entry_sx3_q;
    wire [`MSHR_ENTRIES_NUM-1:0]   pipe_sleep_entry_sx3_q;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_mem_busy_sx;
    wire                           txreq_mshr_bypass_lost_s1;
    wire                           txrsp_mshr_bypass_lost_s1;

    hnf_mshr_bypass `HNF_PARAM_INST
                    u_hnf_mshr_bypass(
                        .clk                                             (clk                                  ),
                        .rst                                             (rst                                  ),
                        .li_mshr_rxreq_valid_s0                          (li_mshr_rxreq_valid_s0               ),
                        .li_mshr_rxreq_qos_s0                            (li_mshr_rxreq_qos_s0                 ),
                        .li_mshr_rxreq_srcid_s0                          (li_mshr_rxreq_srcid_s0               ),
                        .li_mshr_rxreq_txnid_s0                          (li_mshr_rxreq_txnid_s0               ),
                        .li_mshr_rxreq_opcode_s0                         (req_opcode_serviced_s0               ),
                        .li_mshr_rxreq_size_s0                           (li_mshr_rxreq_size_s0                ),
                        .li_mshr_rxreq_addr_s0                           (li_mshr_rxreq_addr_s0                ),
                        .li_mshr_rxreq_ns_s0                             (li_mshr_rxreq_ns_s0                  ),
                        .li_mshr_rxreq_order_s0                          (li_mshr_rxreq_order_s0               ),
                        .li_mshr_rxreq_pcrdtype_s0                       (li_mshr_rxreq_pcrdtype_s0            ),
                        .li_mshr_rxreq_memattr_s0                        (li_mshr_rxreq_memattr_s0             ),
                        .li_mshr_rxreq_tagop_s0                          (li_mshr_rxreq_tagop_s0               ),
                        .li_mshr_rxreq_lpid_s0                           (li_mshr_rxreq_lpid_s0                ),
                        .li_mshr_rxreq_excl_s0                           (req_excl_s0                          ),
                        .li_mshr_rxreq_expcompack_s0                     (li_mshr_rxreq_expcompack_s0          ),
                        .li_mshr_rxreq_wrzero_s0                         (req_wrzero_s0                        ),
                        .li_mshr_rxreq_cw_merge_s0                       (req_cw_merge_s0                      ),
                        .li_mshr_rxreq_atm_fwd_s0                        (req_atm_fwd_s0                       ),
                        .li_mshr_rxreq_l3_alloc_s0                       (req_l3_alloc_s0                      ),
                        .li_mshr_rxreq_stash_wr_tgt_s0                   (req_stash_wr_tgt_s0                  ),
                        .li_mshr_rxreq_tracetag_s0                       (li_mshr_rxreq_tracetag_s0            ),
                        .li_mshr_rxreq_mpam_s0                           (li_mshr_rxreq_mpam_s0                ),
                        .li_mshr_rxreq_rsvdc_s0                          (li_mshr_rxreq_rsvdc_s0               ),
                        .mshr_entry_idx_alloc_s1_q                       (mshr_entry_idx_alloc_s1_q            ),
                        .mshr_alloc_en_s0                                (mshr_alloc_en_s0                     ),
                        .rxreq_cam_hazard_s1_q                           (rxreq_cam_hazard_s1_q                ),
                        .mshr_dn_line_hold_s1                            (mshr_dn_line_hold_s1                 ),
                        .excl_pass_s1                                    (excl_pass_s1                         ),
                        .excl_fail_s1                                    (excl_fail_s1                         ),
                        .txreq_mshr_bypass_won_s1                        (txreq_mshr_bypass_won_s1             ),
                        .txrsp_mshr_bypass_won_s1                        (txrsp_mshr_bypass_won_s1             ),
                        .mshr_txrsp_bypass_valid_s1                      (mshr_txrsp_bypass_valid_s1           ),
                        .mshr_txrsp_bypass_qos_s1                        (mshr_txrsp_bypass_qos_s1             ),
                        .mshr_txrsp_bypass_tgtid_s1                      (mshr_txrsp_bypass_tgtid_s1           ),
                        .mshr_txrsp_bypass_txnid_s1                      (mshr_txrsp_bypass_txnid_s1           ),
                        .mshr_txrsp_bypass_opcode_s1                     (mshr_txrsp_bypass_opcode_s1          ),
                        .mshr_txrsp_bypass_resperr_s1                    (mshr_txrsp_bypass_resperr_s1         ),
                        .mshr_txrsp_bypass_dbid_s1                       (mshr_txrsp_bypass_dbid_s1            ),
                        .mshr_txrsp_bypass_tracetag_s1                   (mshr_txrsp_bypass_tracetag_s1        ),
                        .mshr_txreq_bypass_valid_s1                      (mshr_txreq_bypass_valid_s1           ),
                        .mshr_txreq_bypass_qos_s1                        (mshr_txreq_bypass_qos_s1             ),
                        .mshr_txreq_bypass_txnid_s1                      (mshr_txreq_bypass_txnid_s1           ),
                        .mshr_txreq_bypass_returnnid_s1                  (mshr_txreq_bypass_returnnid_s1       ),
                        .mshr_txreq_bypass_returntxnid_s1                (mshr_txreq_bypass_returntxnid_s1     ),
                        .mshr_txreq_bypass_opcode_s1                     (mshr_txreq_bypass_opcode_s1          ),
                        .mshr_txreq_bypass_tagop_s1                      (mshr_txreq_bypass_tagop_s1           ),
                        .mshr_txreq_bypass_taggroupid_s1                 (mshr_txreq_bypass_taggroupid_s1      ),
                        .mshr_txreq_bypass_size_s1                       (mshr_txreq_bypass_size_s1            ),
                        .mshr_txreq_bypass_addr_s1                       (mshr_txreq_bypass_addr_s1            ),
                        .mshr_txreq_bypass_ns_s1                         (mshr_txreq_bypass_ns_s1              ),
                        .mshr_txreq_bypass_allowretry_s1                 (mshr_txreq_bypass_allowretry_s1      ),
                        .mshr_txreq_bypass_order_s1                      (mshr_txreq_bypass_order_s1           ),
                        .mshr_txreq_bypass_pcrdtype_s1                   (mshr_txreq_bypass_pcrdtype_s1        ),
                        .mshr_txreq_bypass_memattr_s1                    (mshr_txreq_bypass_memattr_s1         ),
                        .mshr_txreq_bypass_dodwt_s1                      (mshr_txreq_bypass_dodwt_s1           ),
                        .mshr_txreq_bypass_tracetag_s1                   (mshr_txreq_bypass_tracetag_s1        ),
                        .mshr_txreq_bypass_mpam_s1                       (mshr_txreq_bypass_mpam_s1            ),
                        .mshr_txreq_bypass_rsvdc_s1                      (mshr_txreq_bypass_rsvdc_s1           ),
                        .txreq_mshr_bypass_lost_s1                       (txreq_mshr_bypass_lost_s1            ),
                        .txrsp_mshr_bypass_lost_s1                       (txrsp_mshr_bypass_lost_s1            )
                    );

    hnf_mshr_global_monitor `HNF_PARAM_INST
                            u_hnf_mshr_global_monitor(
                                .clk                                             (clk                               ),
                                .rst                                             (rst                               ),
                                .mshr_alloc_en_s0                                (mshr_alloc_en_s0                  ),
                                .li_mshr_rxreq_valid_s0                          (li_mshr_rxreq_valid_s0            ),
                                .li_mshr_rxreq_srcid_s0                          (li_mshr_rxreq_srcid_s0            ),
                                .li_mshr_rxreq_opcode_s0                         (li_mshr_rxreq_opcode_s0           ),
                                .li_mshr_rxreq_addr_s0                           (li_mshr_rxreq_addr_s0             ),
                                .li_mshr_rxreq_ns_s0                             (li_mshr_rxreq_ns_s0               ),
                                .li_mshr_rxreq_lpid_s0                           (li_mshr_rxreq_lpid_s0             ),
                                .li_mshr_rxreq_excl_s0                           (req_excl_s0                       ),
                                .excl_pass_s1                                    (excl_pass_s1                      ),
                                .excl_fail_s1                                    (excl_fail_s1                      ),
                                .excl_store_fail_s0                              (excl_store_fail_s0                ),
                                .excl_seq_other_rn_s0                            (excl_seq_other_rn_s0              )
                            );

    hnf_mshr_qos `HNF_PARAM_INST
                 u_hnf_mshr_qos(
                     .clk                                             (clk                               ),
                     .rst                                             (rst                               ),
                     .txrsp_mshr_retryack_won_s1                      (txrsp_mshr_retryack_won_s1        ),
                     .txrsp_mshr_pcrdgnt_won_s2                       (txrsp_mshr_pcrdgnt_won_s2         ),
                     .li_mshr_rxreq_valid_s0                          (li_mshr_rxreq_valid_s0            ),
                     .li_mshr_rxreq_seq_s0                            (li_mshr_rxreq_seq_s0 | li_mshr_rxreq_snpq_s0),
                     .li_mshr_rxreq_qos_s0                            (li_mshr_rxreq_qos_s0              ),
                     .li_mshr_rxreq_srcid_s0                          (li_mshr_rxreq_srcid_s0            ),
                     .li_mshr_rxreq_txnid_s0                          (li_mshr_rxreq_txnid_s0            ),
                     .li_mshr_rxreq_opcode_s0                         (li_mshr_rxreq_opcode_s0           ),
                     .li_mshr_rxreq_allowretry_s0                     (li_mshr_rxreq_allowretry_s0       ),
                     .li_mshr_rxreq_pcrdtype_s0                       (li_mshr_rxreq_pcrdtype_s0         ),
                     .li_mshr_rxreq_tracetag_s0                       (li_mshr_rxreq_tracetag_s0         ),
                     .mshr_dbf_retired_valid_sx1_q                    (mshr_dbf_retired_valid_sx1_q      ),
                     .mshr_dbf_retired_idx_sx1_q                      (mshr_dbf_retired_idx_sx1_q        ),
                     .qos_txrsp_retryack_valid_s1                     (qos_txrsp_retryack_valid_s1       ),
                     .qos_txrsp_retryack_qos_s1                       (qos_txrsp_retryack_qos_s1         ),
                     .qos_txrsp_retryack_tgtid_s1                     (qos_txrsp_retryack_tgtid_s1       ),
                     .qos_txrsp_retryack_txnid_s1                     (qos_txrsp_retryack_txnid_s1       ),
                     .qos_txrsp_retryack_pcrdtype_s1                  (qos_txrsp_retryack_pcrdtype_s1    ),
                     .qos_txrsp_retryack_tracetag_s1                  (qos_txrsp_retryack_tracetag_s1    ),
                     .qos_txrsp_pcrdgnt_valid_s2                      (qos_txrsp_pcrdgnt_valid_s2        ),
                     .qos_txrsp_pcrdgnt_qos_s2                        (qos_txrsp_pcrdgnt_qos_s2          ),
                     .qos_txrsp_pcrdgnt_tgtid_s2                      (qos_txrsp_pcrdgnt_tgtid_s2        ),
                     .qos_txrsp_pcrdgnt_pcrdtype_s2                   (qos_txrsp_pcrdgnt_pcrdtype_s2     ),
                     .rxreq_retry_enable_s0                           (rxreq_retry_enable_s0             ),
                     .qos_active_sx                                   (qos_active_sx                     ),
                     .qos_seq_pool_full_s0_q                          (qos_seq_pool_full_s0_q            ),
                     .mshr_alloc_en_s0                                (mshr_alloc_en_s0                  ),
                     .mshr_alloc_en_s1_q                              (mshr_alloc_en_s1_q                ),
                     .mshr_entry_idx_alloc_s0                         (mshr_entry_idx_alloc_s0           ),
                     .mshr_entry_idx_alloc_s1_q                       (mshr_entry_idx_alloc_s1_q         ),
                     .mshr_entry_alloc_s1_q                           (mshr_entry_alloc_s1_q             )
                 );

    hnf_mshr_addr_buffer `HNF_PARAM_INST
                         u_hnf_mshr_addr_buffer(
                             .clk                                             (clk                               ),
                             .rst                                             (rst                               ),
                             .li_mshr_rxreq_valid_s0                          (li_mshr_rxreq_valid_s0            ),
                             .li_mshr_rxreq_addr_s0                           (li_mshr_rxreq_addr_s0             ),
                             .mshr_alloc_en_s1_q                              (mshr_alloc_en_s1_q                ),
                             .mshr_entry_idx_alloc_s1_q                       (mshr_entry_idx_alloc_s1_q         ),
                             .mshr_entry_alloc_s1_q                           (mshr_entry_alloc_s1_q             ),
                             .mshr_txsnp_rd_idx_sx1_q                         (mshr_txsnp_txnid_sx1_q            ),
                             .mshr_txreq_rd_idx_sx1_q                         (mshr_txreq_txnid_sx1_q            ),
                             .mshr_dbf_retired_idx_sx1_q                      (mshr_dbf_retired_idx_sx1_q        ),
                             .mshr_dbf_retired_valid_sx1_q                    (mshr_dbf_retired_valid_sx1_q      ),
                             .pipe_mshr_addr_sx2_q                            (pipe_mshr_addr_sx2_q              ),
                             .pipe_mshr_addr_valid_sx2_q                      (pipe_mshr_addr_valid_sx2_q        ),
                             .pipe_mshr_addr_idx_sx2_q                        (pipe_mshr_addr_idx_sx2_q          ),
                             .l3_mshr_entry_sx7_q                             (l3_mshr_entry_sx7_q               ),
                             .l3_evict_sx7_q                                  (l3_evict_sx7_q                    ),
                             .l3_evict_addr_sx7_q                             (l3_evict_addr_sx7_q               ),
                             .mshr_l3_entry_idx_sx1_q                         (mshr_l3_entry_idx_sx1_q           ),
                             .rxreq_cam_hazard_s1_q                           (rxreq_cam_hazard_s1_q             ),
                             .rxreq_cam_hazard_entry_s1_q                     (rxreq_cam_hazard_entry_s1_q       ),
                             .mshr_txsnp_addr_sx1                             (mshr_txsnp_addr_sx1               ),
                             .mshr_txreq_addr_sx1                             (mshr_txreq_addr_sx1               ),
                             .pipe_cam_hazard_entry_sx3_q                     (pipe_cam_hazard_entry_sx3_q       ),
                             .pipe_sleep_entry_sx3_q                          (pipe_sleep_entry_sx3_q            ),
                             .mshr_l3_hazard_valid_sx3_q                      (mshr_l3_hazard_valid_sx3_q        ),
                             .pipe_evict_cam_addr_sx4                         (pipe_evict_cam_addr_sx4           ),
                             .pipe_evict_cam_valid_sx4                        (pipe_evict_cam_valid_sx4          ),
                             .pipe_evict_cam_idx_sx4                          (pipe_evict_cam_idx_sx4            ),
                             .mshr_mem_busy_sx                                (mshr_mem_busy_sx                  ),
                             .mshr_evict_hazard_sx5                           (mshr_evict_hazard_sx5             ),
                             .mshr_l3_addr_sx1                                (mshr_l3_addr_sx1                  )
                         );

    hnf_mshr_ctl `HNF_PARAM_INST
                 u_hnf_mshr_ctl(
                     .clk                                             (clk                               ),
                     .rst                                             (rst                               ),
                     .sysco_snp_gen_en                                (sysco_snp_gen_en                  ),
                     .li_mshr_rxreq_valid_s0                          (li_mshr_rxreq_valid_s0            ),
                     .li_mshr_rxreq_seq_s0                            (li_mshr_rxreq_seq_s0              ),
                     .li_mshr_rxreq_snpq_s0                           (li_mshr_rxreq_snpq_s0             ),
                     .snpq_req_rn_s0                                  (snpq_req_rn_s0                    ),
                     .li_mshr_rxreq_qos_s0                            (li_mshr_rxreq_qos_s0              ),
                     .li_mshr_rxreq_srcid_s0                          (li_mshr_rxreq_srcid_s0            ),
                     .li_mshr_rxreq_txnid_s0                          (li_mshr_rxreq_txnid_s0            ),
                     .li_mshr_rxreq_opcode_s0                         (req_opcode_serviced_s0            ),
                     .li_mshr_rxreq_excl_noexok_s0                    (req_excl_noexok_s0                ),
                     .li_mshr_rxreq_wrzero_s0                         (req_wrzero_s0                     ),
                     .li_mshr_rxreq_atomic_s0                         (req_atomic_s0                     ),
                     .li_mshr_rxreq_atomic_rd_s0                      (req_atomic_rd_s0                  ),
                     .li_mshr_rxreq_atomic_op_s0                      (li_mshr_rxreq_opcode_s0           ),
                     .li_mshr_rxreq_endian_s0                         (li_mshr_rxreq_endian_s0           ),
                     .li_mshr_rxreq_stashnid_s0                       (li_mshr_rxreq_stashnid_s0         ),
                     .li_mshr_rxreq_stashnidvalid_s0                  (li_mshr_rxreq_stashnidvalid_s0    ),
                     .li_mshr_rxreq_stashlpid_s0                      (li_mshr_rxreq_stashlpid_s0        ),
                     .li_mshr_rxreq_stashlpidvalid_s0                 (li_mshr_rxreq_stashlpidvalid_s0   ),
                     .li_mshr_rxreq_stash_snpcode_s0                  (req_stash_snpcode_s0              ),
                     .li_mshr_rxreq_cw_s0                             (req_cw_s0                         ),
                     .li_mshr_rxreq_dn_cmo_s0                         (req_dn_cmo_s0                     ),
                     .li_mshr_rxreq_dn_cmo_op_s0                      (req_dn_cmo_op_s0                  ),
                     .li_mshr_rxreq_cw_merge_s0                       (req_cw_merge_s0                   ),
                     .li_mshr_rxreq_atm_fwd_s0                        (req_atm_fwd_s0                    ),
                     .li_mshr_rxreq_persist_rsp_s0                    (req_persist_rsp_s0                ),
                     .li_mshr_rxreq_l3_alloc_s0                       (req_l3_alloc_s0                   ),
                     .li_mshr_rxreq_rdshared_s0                       (req_rdshared_s0                   ),
                     .li_mshr_rxreq_prefunq_s0                        (req_prefunq_s0                    ),
                     .li_mshr_rxreq_stash_sep_s0                      (li_mshr_rxreq_stash_sep_s0        ),
                     .li_mshr_rxreq_size_s0                           (li_mshr_rxreq_size_s0             ),
                     .li_mshr_rxreq_addr_s0                           (li_mshr_rxreq_addr_s0             ),
                     .li_mshr_rxreq_ns_s0                             (li_mshr_rxreq_ns_s0               ),
                     .li_mshr_rxreq_allowretry_s0                     (li_mshr_rxreq_allowretry_s0       ),
                     .li_mshr_rxreq_order_s0                          (li_mshr_rxreq_order_s0            ),
                     .li_mshr_rxreq_pcrdtype_s0                       (li_mshr_rxreq_pcrdtype_s0         ),
                     .li_mshr_rxreq_memattr_s0                        (li_mshr_rxreq_memattr_s0          ),
                     .li_mshr_rxreq_lpid_s0                           (li_mshr_rxreq_lpid_s0             ),
                     .li_mshr_rxreq_tagop_s0                          (li_mshr_rxreq_tagop_s0            ),
                     .li_mshr_rxreq_excl_s0                           (req_excl_s0                       ),
                     .li_mshr_rxreq_snoopme_s0                        (req_snoopme_s0                    ),
                     .li_mshr_rxreq_expcompack_s0                     (li_mshr_rxreq_expcompack_s0       ),
                     .li_mshr_rxreq_tracetag_s0                       (li_mshr_rxreq_tracetag_s0         ),
                     .li_mshr_rxreq_mpam_s0                           (li_mshr_rxreq_mpam_s0             ),
                     .li_mshr_rxreq_rsvdc_s0                          (li_mshr_rxreq_rsvdc_s0            ),
                     .li_mshr_rxdat_valid_s0                          (li_mshr_rxdat_valid_s0            ),
                     .li_mshr_rxdat_txnid_s0                          (li_mshr_rxdat_txnid_s0            ),
                     .li_mshr_rxdat_srcid_s0                          (li_mshr_rxdat_srcid_s0            ),
                     .li_mshr_rxdat_dbid_s0                           (li_mshr_rxdat_dbid_s0             ),
                     .li_mshr_rxdat_opcode_s0                         (li_mshr_rxdat_opcode_s0           ),
                     .li_mshr_rxdat_resp_s0                           (li_mshr_rxdat_resp_s0             ),
                     .li_mshr_rxdat_resperr_s0                        (li_mshr_rxdat_resperr_s0          ),
                     .li_mshr_rxdat_fwdstate_s0                       (li_mshr_rxdat_fwdstate_s0         ),
                     .li_mshr_rxdat_dataid_s0                         (li_mshr_rxdat_dataid_s0           ),
                     .li_mshr_rxdat_tracetag_s0                       (li_mshr_rxdat_tracetag_s0         ),
                     .li_mshr_rxrsp_valid_s0                          (li_mshr_rxrsp_valid_s0            ),
                     .li_mshr_rxrsp_srcid_s0                          (li_mshr_rxrsp_srcid_s0            ),
                     .li_mshr_rxrsp_txnid_s0                          (li_mshr_rxrsp_txnid_s0            ),
                     .li_mshr_rxrsp_opcode_s0                         (li_mshr_rxrsp_opcode_s0           ),
                     .li_mshr_rxrsp_resp_s0                           (li_mshr_rxrsp_resp_s0             ),
                     .li_mshr_rxrsp_resperr_s0                        (li_mshr_rxrsp_resperr_s0          ),
                     .li_mshr_rxrsp_fwdstate_s0                       (li_mshr_rxrsp_fwdstate_s0         ),
                     .li_mshr_rxrsp_dbid_s0                           (li_mshr_rxrsp_dbid_s0             ),
                     .li_mshr_rxrsp_pcrdtype_s0                       (li_mshr_rxrsp_pcrdtype_s0         ),
                     .li_mshr_rxrsp_tracetag_s0                       (li_mshr_rxrsp_tracetag_s0         ),
                     .excl_pass_s1                                    (excl_pass_s1                      ),
                     .excl_fail_s1                                    (excl_fail_s1                      ),
                     .txreq_mshr_bypass_lost_s1                           (txreq_mshr_bypass_lost_s1             ),
                     .txrsp_mshr_bypass_lost_s1                           (txrsp_mshr_bypass_lost_s1             ),
                     .mshr_alloc_en_s0                                (mshr_alloc_en_s0                  ),
                     .mshr_alloc_en_s1_q                              (mshr_alloc_en_s1_q                ),
                     .mshr_entry_idx_alloc_s0                         (mshr_entry_idx_alloc_s0           ),
                     .mshr_entry_idx_alloc_s1_q                       (mshr_entry_idx_alloc_s1_q         ),
                     .rxreq_cam_hazard_s1_q                           (rxreq_cam_hazard_s1_q             ),
                     .rxreq_cam_hazard_entry_s1_q                     (rxreq_cam_hazard_entry_s1_q       ),
                     .mshr_l3_hazard_valid_sx3_q                      (mshr_l3_hazard_valid_sx3_q        ),
                     .mshr_mem_busy_sx                                (mshr_mem_busy_sx                  ),
                     .mshr_dn_line_hold_s1                            (mshr_dn_line_hold_s1              ),
                     .pipe_cam_hazard_entry_sx3_q                     (pipe_cam_hazard_entry_sx3_q       ),
                     .pipe_sleep_entry_sx3_q                          (pipe_sleep_entry_sx3_q            ),
                     .txreq_mshr_won_sx1                              (txreq_mshr_won_sx1                ),
                     .txrsp_mshr_won_sx1                              (txrsp_mshr_won_sx1                ),
                     .txsnp_mshr_busy_sx1                             (txsnp_mshr_busy_sx1               ),
                     .txdat_mshr_busy_sx                              (txdat_mshr_busy_sx                ),
                     .txdat_mshr_rd_idx_sx2                           (txdat_mshr_rd_idx_sx2             ),
                     .txdat_mshr_rd_to_rn_sx2                         (txdat_mshr_rd_to_rn_sx2           ),
                     .txdat_mshr_rd_sent_sx2                          (txdat_mshr_rd_sent_sx2            ),
                     .txdat_mshr_clr_dbf_busy_valid_sx3               (txdat_mshr_clr_dbf_busy_valid_sx3 ),
                     .dbf_mshr_be_full_sx                             (dbf_mshr_be_full_sx               ),
                     .dbf_mshr_tagmatch_pass_sx                       (dbf_mshr_tagmatch_pass_sx         ),
                     .dbf_mshr_be_full_s0                             (dbf_mshr_be_full_s0               ),
                     .dbf_mshr_tags_full_sx                           (dbf_mshr_tags_full_sx             ),
                     .dbf_mshr_tags_any_sx                            (dbf_mshr_tags_any_sx              ),
                     .dbf_mshr_tags_dirty_sx                          (dbf_mshr_tags_dirty_sx            ),
                     .dbf_mshr_tags_full_s0                           (dbf_mshr_tags_full_s0             ),
                     .txdat_mshr_clr_dbf_busy_idx_sx3                 (txdat_mshr_clr_dbf_busy_idx_sx3   ),
                     .l3_opcode_sx7_q                                 (l3_opcode_sx7_q                   ),
                     .l3_mshr_entry_sx7_q                             (l3_mshr_entry_sx7_q               ),
                     .l3_memrd_sx7_q                                  (l3_memrd_sx7_q                    ),
                     .l3_hit_sx7_q                                    (l3_hit_sx7_q                      ),
                     .l3_sfhit_sx7_q                                  (l3_sfhit_sx7_q                    ),
                     .l3_rn_absent_sx7_q                              (l3_rn_absent_sx7_q                ),
                     .l3_pipeval_sx7_q                                (l3_pipeval_sx7_q                  ),
                     .l3_mshr_wr_op_sx7_q                             (l3_mshr_wr_op_sx7_q               ),
                     .l3_snpdirect_sx7_q                              (l3_snpdirect_sx7_q                ),
                     .l3_snpbrd_sx7_q                                 (l3_snpbrd_sx7_q                   ),
                     .l3_snp_bit_sx7_q                                (l3_snp_bit_sx7_q                  ),
                     .l3_stash_bit_sx7_q                              (l3_stash_bit_sx7_q                ),
                     .l3_replay_sx7_q                                 (l3_replay_sx7_q                   ),
                     .l3_hit_d_sx7_q                                  (l3_hit_d_sx7_q                    ),
                     .l3_evict_sx7_q                                  (l3_evict_sx7_q                    ),
                     .l3_evict_addr_sx7_q                             (l3_evict_addr_sx7_q               ),
                     .l3_tags_full_sx7_q                              (l3_tags_full_sx7_q                ),
                     .l3_tags_dirty_sx7_q                             (l3_tags_dirty_sx7_q               ),
                     .mshr_dbf_rd_idx_sx1_q                           (mshr_dbf_rd_idx_sx1_q             ),
                     .mshr_dbf_rd_valid_sx1_q                         (mshr_dbf_rd_valid_sx1_q           ),
                     .mshr_dbf_rd_to_rn_sx1_q                         (mshr_dbf_rd_to_rn_sx1_q           ),
                     .mshr_dbf_atm_set_s0                              (mshr_dbf_atm_set_s0),
                     .mshr_dbf_atm_idx_s0                              (mshr_dbf_atm_idx_s0),
                     .mshr_dbf_atm_op_s0                               (mshr_dbf_atm_op_s0),
                     .mshr_dbf_atm_off_s0                              (mshr_dbf_atm_off_s0),
                     .mshr_dbf_atm_len_s0                              (mshr_dbf_atm_len_s0),
                     .mshr_dbf_atm_end_s0                              (mshr_dbf_atm_end_s0),
                     .mshr_dbf_rd_atm_sx1                              (mshr_dbf_rd_atm_sx1),
                     .mshr_dbf_rd_atm_fwd_sx1                              (mshr_dbf_rd_atm_fwd_sx1),
                     .mshr_dbf_rd_atm_be_sx1                           (mshr_dbf_rd_atm_be_sx1),
                     .mshr_dbf_rd_atm_pe_sx1                           (mshr_dbf_rd_atm_pe_sx1),
                     .mshr_dbf_rd_pe_sx1                               (mshr_dbf_rd_pe_sx1),
                     .mshr_dbf_home_fill_idx_sx1_q                     (mshr_dbf_home_fill_idx_sx1_q       ),
                     .mshr_dbf_home_fill_valid_sx1_q                   (mshr_dbf_home_fill_valid_sx1_q     ),
                     .mshr_dbf_home_fill_be_sx1_q                      (mshr_dbf_home_fill_be_sx1_q        ),
                     .mshr_dbf_home_fill_pe_sx1_q                      (mshr_dbf_home_fill_pe_sx1_q        ),
                     .mshr_dbf_retired_idx_sx1_q                      (mshr_dbf_retired_idx_sx1_q        ),
                     .mshr_dbf_retired_valid_sx1_q                    (mshr_dbf_retired_valid_sx1_q      ),
                     .mshr_txreq_valid_sx1_q                          (mshr_txreq_valid_sx1_q            ),
                     .mshr_txreq_qos_sx1                              (mshr_txreq_qos_sx1                ),
                     .mshr_txreq_txnid_sx1_q                          (mshr_txreq_txnid_sx1_q            ),
                     .mshr_txreq_returnnid_sx1                        (mshr_txreq_returnnid_sx1          ),
                     .mshr_txreq_returntxnid_sx1                      (mshr_txreq_returntxnid_sx1        ),
                     .mshr_txreq_opcode_sx1                           (mshr_txreq_opcode_sx1             ),
                     .mshr_txreq_tagop_sx1                            (mshr_txreq_tagop_sx1              ),
                     .mshr_txreq_taggroupid_sx1                       (mshr_txreq_taggroupid_sx1         ),
                     .mshr_txreq_size_sx1                             (mshr_txreq_size_sx1               ),
                     .mshr_txreq_ns_sx1                               (mshr_txreq_ns_sx1                 ),
                     .mshr_snp_outstanding_sx                         (mshr_snp_outstanding_sx           ),
                     .mshr_txreq_allowretry_sx1                       (mshr_txreq_allowretry_sx1         ),
                     .mshr_txreq_order_sx1                            (mshr_txreq_order_sx1              ),
                     .mshr_txreq_pcrdtype_sx1                         (mshr_txreq_pcrdtype_sx1           ),
                     .mshr_txreq_memattr_sx1                          (mshr_txreq_memattr_sx1            ),
                     .mshr_txreq_dodwt_sx1                            (mshr_txreq_dodwt_sx1              ),
                     .mshr_txreq_tracetag_sx1                         (mshr_txreq_tracetag_sx1           ),
                     .mshr_txreq_endian_sx1                           (mshr_txreq_endian_sx1             ),
                     .mshr_txreq_mpam_sx1                             (mshr_txreq_mpam_sx1               ),
                     .mshr_txreq_rsvdc_sx1                            (mshr_txreq_rsvdc_sx1              ),
                     .mshr_txrsp_valid_sx1_q                          (mshr_txrsp_valid_sx1_q            ),
                     .mshr_txrsp_qos_sx1                              (mshr_txrsp_qos_sx1                ),
                     .mshr_txrsp_tgtid_sx1                            (mshr_txrsp_tgtid_sx1              ),
                     .mshr_txrsp_txnid_sx1_q                          (mshr_txrsp_txnid_sx1_q            ),
                     .mshr_txrsp_opcode_sx1                           (mshr_txrsp_opcode_sx1             ),
                     .mshr_txrsp_resperr_sx1                          (mshr_txrsp_resperr_sx1            ),
                     .mshr_txrsp_resp_sx1                             (mshr_txrsp_resp_sx1               ),
                     .mshr_txrsp_dbid_sx1                             (mshr_txrsp_dbid_sx1               ),
                     .mshr_txrsp_tracetag_sx1                         (mshr_txrsp_tracetag_sx1           ),
                     .mshr_txsnp_valid_sx1_q                          (mshr_txsnp_valid_sx1_q            ),
                     .mshr_txsnp_qos_sx1                              (mshr_txsnp_qos_sx1                ),
                     .mshr_txsnp_txnid_sx1_q                          (mshr_txsnp_txnid_sx1_q            ),
                     .mshr_txsnp_fwdnid_sx1                           (mshr_txsnp_fwdnid_sx1             ),
                     .mshr_txsnp_fwdtxnid_sx1                         (mshr_txsnp_fwdtxnid_sx1           ),
                     .mshr_txsnp_opcode_sx1                           (mshr_txsnp_opcode_sx1             ),
                     .mshr_txsnp_ns_sx1                               (mshr_txsnp_ns_sx1                 ),
                     .mshr_txsnp_rettosrc_sx1                         (mshr_txsnp_rettosrc_sx1           ),
                     .mshr_txsnp_tracetag_sx1                         (mshr_txsnp_tracetag_sx1           ),
                     .mshr_txsnp_mpam_sx1                             (mshr_txsnp_mpam_sx1               ),
                     .mshr_txsnp_rn_vec_sx1                           (mshr_txsnp_rn_vec_sx1             ),
                     .mshr_txsnp_stash_vec_sx1                        (mshr_txsnp_stash_vec_sx1          ),
                     .mshr_txsnp_stash_opcode_sx1                     (mshr_txsnp_stash_opcode_sx1       ),
                     .mshr_txsnp_stash_lpid_sx1                       (mshr_txsnp_stash_lpid_sx1         ),
                     .mshr_txdat_tgtid_sx2                            (mshr_txdat_tgtid_sx2              ),
                     .mshr_txdat_txnid_sx2                            (mshr_txdat_txnid_sx2              ),
                     .mshr_txdat_opcode_sx2                           (mshr_txdat_opcode_sx2             ),
                     .mshr_txdat_resp_sx2                             (mshr_txdat_resp_sx2               ),
                     .mshr_txdat_resperr_sx2                          (mshr_txdat_resperr_sx2            ),
                     .mshr_txdat_dbid_sx2                             (mshr_txdat_dbid_sx2               ),
                     .mshr_txdat_ccid_sx2                             (mshr_txdat_ccid_sx2               ),
                     .mshr_txdat_tracetag_sx2                         (mshr_txdat_tracetag_sx2           ),
                     .mshr_dbf_rd_tagop_sx1                           (mshr_dbf_rd_tagop_sx1             ),
                     .mshr_dbf_rd_dn_tagop_sx1                        (mshr_dbf_rd_dn_tagop_sx1          ),
                     .mshr_l3_fill_sx1_q                              (mshr_l3_fill_sx1_q                ),
                     .mshr_l3_rnf_sx1_q                               (mshr_l3_rnf_sx1_q                 ),
                     .mshr_l3_seq_retire_sx1_q                        (mshr_l3_seq_retire_sx1_q          ),
                     .snpq_rsp_valid                                  (snpq_rsp_valid                    ),
                     .snpq_rsp_sent                                   (snpq_rsp_sent                     ),
                     .snpq_rsp_resp                                   (snpq_rsp_resp                     ),
                     .snpq_rsp_resperr                                (snpq_rsp_resperr                  ),
                     .mshr_l3_opcode_sx1_q                            (mshr_l3_opcode_sx1_q              ),
                     .mshr_l3_snoopme_sx1_q                           (mshr_l3_snoopme_sx1_q             ),
                     .mshr_l3_stash_nid_sx1_q                         (mshr_l3_stash_nid_sx1_q           ),
                     .mshr_l3_stash_v_sx1_q                           (mshr_l3_stash_v_sx1_q             ),
                     .mshr_stash_pull_issued_sx                       (mshr_stash_pull_issued_sx         ),
                     .mshr_l3_req_en_sx1_q                            (mshr_l3_req_en_sx1_q              ),
                     .mshr_l3_dn_err_sx1_q                            (mshr_l3_dn_err_sx1_q              ),
                     .mshr_l3_alloc_sx1_q                             (mshr_l3_alloc_sx1_q               ),
                     .mshr_l3_entry_idx_sx1_q                         (mshr_l3_entry_idx_sx1_q           ),
                     .mshr_l3_fill_dirty_sx1_q                        (mshr_l3_fill_dirty_sx1_q          )
                 );


endmodule
