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
*    Jianxing Wang <wangjianxing@bosc.ac.cn>
*    Ziqing Li <liziqing@bosc.ac.cn>
*    Hongyu Gao <gaohongyu@bosc.ac.cn>
*    Bingcheng Jin <jinbingcheng@bosc.ac.cn>
*    Wenhao Li <liwenhao@bosc.ac.cn>
*    Li Zhao <lizhao@bosc.ac.cn>
*    Nana Cai <cainana@bosc.ac.cn>
*    Qichao Xie <xieqichao@bosc.ac.cn>
*    Chunyan Lin <linchunyan@bosc.ac.cn>
*    Guo Bing <guobing@bosc.ac.cn>
*    Xiaotian Cao <caoxiaotian@bosc.ac.cn>
*/

`include "hnf_defines.svh"
`include "hnf_param.svh"

module hnf_mshr_ctl `HNF_PARAM
    (
    //global inputs
    input  wire                                clk,
    input  wire                                rst,
    // Table 15-1 (p.15-468, MUST): the Requester interfaces the Home may generate a
    // new Snoop request to, one bit per RNF_NID_LIST_PARAM entry.
    input  wire [HNF_MSHR_RNF_NUM_PARAM-1:0]   sysco_snp_gen_en,

    //inputs related to request handling from hnf_link_rxreq_parse
    input  wire                                li_mshr_rxreq_valid_s0,
    input  wire                                li_mshr_rxreq_seq_s0,
    input  wire                                li_mshr_rxreq_snpq_s0,
    input  wire [`RNF_WIDTH-1:0]               snpq_req_rn_s0,
    input  wire [3:0]                          li_mshr_rxreq_qos_s0,
    input  wire [chie_pkg::NID_WIDTH-1:0]      li_mshr_rxreq_srcid_s0,
    input  wire [11:0]                         li_mshr_rxreq_txnid_s0,
    input  chie_pkg::req_opcode_e              li_mshr_rxreq_opcode_s0,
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
    input  wire                                li_mshr_rxreq_excl_noexok_s0,
    // chie_pkg::write_zero() of the request as sent. The opcode this
    // module decodes is the one hnf_serviced_as() maps it to, so nothing else
    // here can still tell a Write Zero from the *Full write it is serviced as.
    input  wire                                li_mshr_rxreq_wrzero_s0,
    // chie_pkg::combined_write() of the request as sent; the opcode this
    // module decodes is the write leg alone, and the CMO leg is answered CompCMO.
    input  wire                                li_mshr_rxreq_cw_s0,
    // ... and whether it leaves for the Subordinate as one Combined Write (SS16.2.2).
    input  wire                                li_mshr_rxreq_cw_merge_s0,
    // ... and whether it is an Atomic passed to the Subordinate (SS16.3.2), serviced as WriteNoSnpPtl.
    input  wire                                li_mshr_rxreq_atm_fwd_s0,
    // opennoc_hnf_pkg::hnf_dn_cmo_of() of the request as sent: whether it owes the
    // Subordinate a CMO and which; and whether its deferred response is a CompPersist
    // rather than a Comp or CompCMO.
    input  wire                                li_mshr_rxreq_dn_cmo_s0,
    input  chie_pkg::req_opcode_e              li_mshr_rxreq_dn_cmo_op_s0,
    input  wire                                li_mshr_rxreq_persist_rsp_s0,
    input  wire                                li_mshr_rxreq_l3_alloc_s0,
    // opennoc_hnf_pkg::hnf_read_shared() / hnf_read_prefer_unique() of the request as
    // sent: hnf_serviced_as() folds both into another read, and the snoop each owes
    // is not that read's.
    input  wire                                li_mshr_rxreq_rdshared_s0,
    input  wire                                li_mshr_rxreq_prefunq_s0,
    input  wire                                li_mshr_rxreq_expcompack_s0,
    input  wire                                li_mshr_rxreq_tracetag_s0,
    input  chie_pkg::mpam_s                    li_mshr_rxreq_mpam_s0,
    input  chie_pkg::req_rsvdc_t               li_mshr_rxreq_rsvdc_s0,
    input  wire                                li_mshr_rxreq_stash_sep_s0,
    input  wire                                li_mshr_rxreq_atomic_s0,
    input  wire                                li_mshr_rxreq_atomic_rd_s0,
    input  chie_pkg::req_opcode_e              li_mshr_rxreq_atomic_op_s0,
    input  wire                                li_mshr_rxreq_endian_s0,
    input  wire [chie_pkg::NID_WIDTH-1:0]      li_mshr_rxreq_stashnid_s0,
    input  wire                                li_mshr_rxreq_stashnidvalid_s0,
    input  wire [4:0]                          li_mshr_rxreq_stashlpid_s0,
    input  wire                                li_mshr_rxreq_stashlpidvalid_s0,
    input  chie_pkg::snp_opcode_e              li_mshr_rxreq_stash_snpcode_s0,
    input  wire                                li_mshr_rxreq_snoopme_s0,

    //inputs related to data handling from hnf_link_rxreq_parse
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

    //inputs related to response handling from hnf_link_rxreq_parse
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

    //inputs from hnf_mshr_global_monitor
    input  wire                                excl_pass_s1,
    input  wire                                excl_fail_s1,

    //inputs from hnf_mshr_bypass
    input  wire                                txreq_mshr_bypass_lost_s1,
    input  wire                                txrsp_mshr_bypass_lost_s1,

    //inputs from hnf_mshr_qos
    input  wire                                mshr_alloc_en_s0,
    input  wire                                mshr_alloc_en_s1_q,
    input  wire [`MSHR_ENTRIES_WIDTH-1:0]      mshr_entry_idx_alloc_s0,
    input  wire [`MSHR_ENTRIES_WIDTH-1:0]      mshr_entry_idx_alloc_s1_q,

    //inputs from hnf_mshr_addr_buffer
    input  wire                                rxreq_cam_hazard_s1_q,
    input  wire [`MSHR_ENTRIES_NUM-1:0]        rxreq_cam_hazard_entry_s1_q,
    input  wire                                mshr_l3_hazard_valid_sx3_q,
    input  wire [`MSHR_ENTRIES_NUM-1:0]        pipe_cam_hazard_entry_sx3_q,
    input  wire [`MSHR_ENTRIES_NUM-1:0]        pipe_sleep_entry_sx3_q,

    //inputs from hnf_link_txreq_wrap
    input  wire                                txreq_mshr_won_sx1,

    //inputs from hnf_link_txrsp_wrap
    input  wire                                txrsp_mshr_won_sx1,

    //inputs from hnf_link_txsnp_wrap
    input  wire                                txsnp_mshr_busy_sx1,

    //inputs from hnf_link_txdat_wrap
    input  wire                                txdat_mshr_busy_sx,
    input  wire [`MSHR_ENTRIES_WIDTH-1:0]      txdat_mshr_rd_idx_sx2,
    input  wire                                txdat_mshr_rd_to_rn_sx2,
    input  wire                                txdat_mshr_rd_sent_sx2,
    input  wire                                txdat_mshr_clr_dbf_busy_valid_sx3,
    input  wire [`MSHR_ENTRIES_NUM-1:0]        dbf_mshr_be_full_sx,
    input  wire [`MSHR_ENTRIES_NUM-1:0]        dbf_mshr_tagmatch_pass_sx,
    input  wire [`MSHR_ENTRIES_NUM-1:0]        dbf_mshr_tags_full_sx,
    input  wire [`MSHR_ENTRIES_NUM-1:0]        dbf_mshr_tags_any_sx,
    input  wire [`MSHR_ENTRIES_NUM-1:0]        dbf_mshr_tags_dirty_sx,
    input  wire                                dbf_mshr_tags_full_s0,
    input  wire                                dbf_mshr_be_full_s0,
    input  wire [`MSHR_ENTRIES_WIDTH-1:0]      txdat_mshr_clr_dbf_busy_idx_sx3,

    //inputs from hnf_cache_pipeline
    input  chie_pkg::req_opcode_e              l3_opcode_sx7_q,
    input  wire [`MSHR_ENTRIES_WIDTH-1:0]      l3_mshr_entry_sx7_q,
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
    input  wire                                l3_evict_sx7_q,
    input  wire [chie_pkg::REQ_ADDR_WIDTH-1:0] l3_evict_addr_sx7_q,
    input  wire                                l3_tags_full_sx7_q,
    input  wire                                l3_tags_dirty_sx7_q,

    //outputs to hnf_data_buffer
    output logic [`MSHR_ENTRIES_WIDTH-1:0]     mshr_dbf_rd_idx_sx1_q,
    output logic                               mshr_dbf_rd_valid_sx1_q,
    // Whether this buffer read is the entry's RN-bound CompData or its SN-bound
    // NonCopyBackWrData. An entry can owe both, so the direction belongs to the
    // read that won arbitration and not to the entry -- it is latched here and
    // returned as txdat_mshr_rd_to_rn_sx2 with the read it describes.
    output logic                               mshr_dbf_rd_to_rn_sx1_q,
    // The line of zeros the Home sources for the two transactions that get their
    // data from nowhere else: an errored read (Sec 9.4.4 p.9-342, MUST, still
    // returns its data packets) and a Write Zero (Table 4-39 p.4-219 gives it a
    // WriteData response of None).
    output logic                               mshr_dbf_atm_set_s0,
    output logic [`MSHR_ENTRIES_WIDTH-1:0]     mshr_dbf_atm_idx_s0,
    output chie_pkg::req_opcode_e              mshr_dbf_atm_op_s0,
    output logic [5:0]                         mshr_dbf_atm_off_s0,
    output logic [6:0]                         mshr_dbf_atm_len_s0,
    output logic                               mshr_dbf_atm_end_s0,
    output logic                               mshr_dbf_rd_atm_sx1,
    output logic                               mshr_dbf_rd_atm_fwd_sx1,
    output logic [`CACHE_BE_WIDTH-1:0]         mshr_dbf_rd_atm_be_sx1,
    output logic [`HNF_PKTS-1:0]               mshr_dbf_rd_atm_pe_sx1,
    output logic [`HNF_PKTS-1:0]               mshr_dbf_rd_pe_sx1,
    output logic [1:0]                         mshr_dbf_rd_tagop_sx1,
    output logic [1:0]                         mshr_dbf_rd_dn_tagop_sx1,
    output logic [1:0]                         mshr_txreq_tagop_sx1,
    output wire [7:0]                          mshr_txreq_taggroupid_sx1,
    output logic [`MSHR_ENTRIES_WIDTH-1:0]     mshr_dbf_home_fill_idx_sx1_q,
    output logic                               mshr_dbf_home_fill_valid_sx1_q,
    output logic [`CACHE_BE_WIDTH-1:0]         mshr_dbf_home_fill_be_sx1_q,
    output logic [`HNF_PKTS-1:0]               mshr_dbf_home_fill_pe_sx1_q,
    output logic [`MSHR_ENTRIES_WIDTH-1:0]     mshr_dbf_retired_idx_sx1_q,
    output logic                               mshr_dbf_retired_valid_sx1_q,

    //outputs to hnf_link_txreq_wrap
    output logic                               mshr_txreq_valid_sx1_q,
    output wire [3:0]                          mshr_txreq_qos_sx1,
    output logic [11:0]                        mshr_txreq_txnid_sx1_q,
    output wire [chie_pkg::NID_WIDTH-1:0]      mshr_txreq_returnnid_sx1,
    output wire [12-1:0]                       mshr_txreq_returntxnid_sx1,
    output chie_pkg::req_opcode_e              mshr_txreq_opcode_sx1,
    output chie_pkg::size_e                    mshr_txreq_size_sx1,
    output wire                                mshr_txreq_ns_sx1,
    output logic [HNF_MSHR_RNF_NUM_PARAM-1:0]  mshr_snp_outstanding_sx,
    output wire                                mshr_txreq_allowretry_sx1,
    output chie_pkg::order_e                   mshr_txreq_order_sx1,
    output wire [3:0]                          mshr_txreq_pcrdtype_sx1,
    output chie_pkg::memattr_s                 mshr_txreq_memattr_sx1,
    output wire                                mshr_txreq_dodwt_sx1,
    output wire                                mshr_txreq_tracetag_sx1,
    output wire                                mshr_txreq_endian_sx1  ,
    output chie_pkg::mpam_s                    mshr_txreq_mpam_sx1,
    output chie_pkg::req_rsvdc_t               mshr_txreq_rsvdc_sx1,

    //outputs to hnf_link_txrsp_wrap
    output logic                               mshr_txrsp_valid_sx1_q,
    output wire [3:0]                          mshr_txrsp_qos_sx1,
    output wire [chie_pkg::NID_WIDTH-1:0]      mshr_txrsp_tgtid_sx1,
    output logic [11:0]                        mshr_txrsp_txnid_sx1_q,
    output chie_pkg::rsp_opcode_e              mshr_txrsp_opcode_sx1,
    output chie_pkg::resp_err_e                mshr_txrsp_resperr_sx1,
    output chie_pkg::resp_state_e              mshr_txrsp_resp_sx1,
    output wire [11:0]                         mshr_txrsp_dbid_sx1,
    output wire                                mshr_txrsp_tracetag_sx1,

    //outputs to hnf_link_txsnp_wrap
    output logic                               mshr_txsnp_valid_sx1_q,
    output wire [3:0]                          mshr_txsnp_qos_sx1,
    output logic [11:0]                        mshr_txsnp_txnid_sx1_q,
    output wire [chie_pkg::NID_WIDTH-1:0]      mshr_txsnp_fwdnid_sx1,
    output wire [11:0]                         mshr_txsnp_fwdtxnid_sx1,
    output chie_pkg::snp_opcode_e              mshr_txsnp_opcode_sx1,
    output wire [HNF_MSHR_RNF_NUM_PARAM-1:0]   mshr_txsnp_stash_vec_sx1,
    output chie_pkg::snp_opcode_e              mshr_txsnp_stash_opcode_sx1,
    output wire [5:0]                          mshr_txsnp_stash_lpid_sx1,
    output wire                                mshr_txsnp_ns_sx1,
    output wire                                mshr_txsnp_rettosrc_sx1,
    output wire                                mshr_txsnp_tracetag_sx1,
    output chie_pkg::mpam_s                    mshr_txsnp_mpam_sx1,
    output wire [HNF_MSHR_RNF_NUM_PARAM-1:0]   mshr_txsnp_rn_vec_sx1,

    //outputs to hnf_link_txdat_wrap
    output logic [chie_pkg::NID_WIDTH-1:0]     mshr_txdat_tgtid_sx2,
    output logic [11:0]                        mshr_txdat_txnid_sx2,
    output chie_pkg::dat_opcode_e              mshr_txdat_opcode_sx2,
    output chie_pkg::resp_state_e              mshr_txdat_resp_sx2,
    output chie_pkg::resp_err_e                mshr_txdat_resperr_sx2,
    output logic [11:0]                        mshr_txdat_dbid_sx2,
    output logic [1:0]                         mshr_txdat_ccid_sx2,
    output logic                               mshr_txdat_tracetag_sx2,

    //outputs to hnf_cache_pipeline
    output logic                               mshr_l3_fill_sx1_q,
    output logic [CHIE_NID_WIDTH_PARAM-1:0]    mshr_l3_rnf_sx1_q,
    output logic                               mshr_l3_seq_retire_sx1_q,

    // SS4.3 (p.4-192, MUST): the Snoopee's precise state, from the SnpQuery port's snoop.
    output wire                                snpq_rsp_valid,
    output wire                                snpq_rsp_sent,
    output chie_pkg::resp_state_e              snpq_rsp_resp,
    output chie_pkg::resp_err_e                snpq_rsp_resperr,
    output chie_pkg::req_opcode_e              mshr_l3_opcode_sx1_q,
    output logic                               mshr_l3_snoopme_sx1_q,
    output logic [chie_pkg::NID_WIDTH-1:0]     mshr_l3_stash_nid_sx1_q,
    output logic                               mshr_l3_stash_v_sx1_q,
    output wire  [`MSHR_ENTRIES_NUM-1:0]       mshr_stash_pull_issued_sx,
    output logic                               mshr_l3_req_en_sx1_q,
    // Sec 9.3 (p.9-336, MUST): of an errored transaction's data packets "the data
    // values are not required to be valid", so this fill's line must not be allocated
    // into the System cache and later served as OK.
    output logic                               mshr_l3_dn_err_sx1_q,
    output logic                               mshr_l3_alloc_sx1_q,
    output logic [`MSHR_ENTRIES_WIDTH-1:0]     mshr_l3_entry_idx_sx1_q,
    output logic                               mshr_l3_fill_dirty_sx1_q,



    output wire [`MSHR_ENTRIES_NUM-1:0]        mshr_mem_busy_sx,                  //outputs to hnf_mshr_addr_buffer
    output wire                                mshr_dn_line_hold_s1               //outputs to hnf_mshr_bypass
    );
    //internal signals
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_entry_valid_sx_q;
    // only through this structure.
    // every sleeper but the last -- unrecoverably, since sleep_sx_q is cleared
    // writeback blocks every request to that line, and a single slot would lose
    // One bit per sleeper, not one successor index: an entry that owes a victim
    logic [`MSHR_ENTRIES_NUM-1:0]        need_to_wakeup_vec_sx_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        sleep_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_can_alloc_entry_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_rdnosnp_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_ro_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_roinv_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_rdnosd_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_ru_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_rc_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_wrnosnp_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_wrnosnpp_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_wu_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_wup_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_wuf_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_wb_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_wc_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_we_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_mu_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_cu_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_evi_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_cs_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_ci_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_seq_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_err_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_errrd_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_errwrdat_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_excl_fail_s2_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_sn_order_s1_q;
    chie_pkg::req_opcode_e               mshr_opcode_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [3:0]                          mshr_qos_s1_q[0:`MSHR_ENTRIES_NUM-1];
    chie_pkg::memattr_s                  mshr_memattr_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [chie_pkg::NID_WIDTH-1:0]      mshr_srcid_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`RNF_NUM-1:0]                 mshr_rxreq_srcid_onehot_s0;
    logic [`RNF_NUM-1:0]                 mshr_srcid_onehot_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [11:0]                         mshr_txnid_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_excl_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_excl_noexok_s1_q;
    chie_pkg::size_e                     mshr_size_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [chie_pkg::REQ_ADDR_WIDTH-1:0] mshr_addr_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic                                mshr_tracetag_s1_q[0:`MSHR_ENTRIES_NUM-1];
    chie_pkg::mpam_s                     mshr_mpam_s1_q[0:`MSHR_ENTRIES_NUM-1];
    chie_pkg::req_rsvdc_t                mshr_rsvdc_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic                                mshr_stash_sep_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_atomic_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_atomicrd_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_endian_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_snoopme_s1_q;
    logic [chie_pkg::NID_WIDTH-1:0]      mshr_stash_nid_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_stash_v_s1_q;
    logic [5:0]                          mshr_stash_lpid_s1_q[0:`MSHR_ENTRIES_NUM-1];
    chie_pkg::snp_opcode_e               mshr_stash_snpcode_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`RNF_NUM-1:0]                 mshr_stash_bit_sx8_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_stash_pull_s1_q;
    logic [chie_pkg::NID_WIDTH-1:0]      mshr_stash_pull_srcid_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [11:0]                         mshr_stash_pull_txnid_s1_q[0:`MSHR_ENTRIES_NUM-1];
    chie_pkg::req_opcode_e               mshr_stash_pull_rd_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_stash_pull_tracetag_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_stash_pull_set_s0;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_stash_pull_on_rsp_s0;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_stash_pull_issued_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_stash_pull_pend_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_stash_pull_busy_sx_q;
    logic                                mshr_txdat_stash_pull_sx2;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_stash_pull_go_sx;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_atm_dat_sent_sx_q;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_atm_dat_owed_sx;
    chie_pkg::req_opcode_e               mshr_atomic_op_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_wrzero_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_cw_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_cw_merge_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_atm_fwd_s1_q;
    // The Subordinate's CompData for a passed-on AtomicLoad/Swap/Compare has arrived.
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_atm_fwd_rd_done_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_compcmo_entry_vec_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_dn_cmo_s1_q;
    chie_pkg::req_opcode_e               mshr_dn_cmo_op_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_persist_rsp_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_rdshared_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_prefunq_s1_q;
    wire                                 l3_snp_dct_ok_sx7;
    logic [7:0]                          mshr_pgroupid_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_mem_cmo_busy_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_mem_cmo_rdy_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_mem_cmo_sent_sx_q;
    // The entry's write went to the Subordinate as a WriteNoSnpZero, which takes no data.
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_zero_dn_sent_sx_q;
    // SS2.3.4 Alt 3b1 (p.2-72): a StashOnceSep's Comp, sent apart from its StashDone.
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_sd_comp_rdy_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_sd_comp_sent_sx_q;
    // SS2.6.2 step 4 (p.2-102): a persistent CMO's Comp or CompCMO, sent apart from its Persist.
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_ps_half_rdy_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_ps_half_sent_sx_q;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_ps_half_rdy_set_sx;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_txrsp_won_entry_sx;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_cw_owed_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_cw_rdy_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_tagmatch_owed_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_tagmatch_rdy_sx_q;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_tagmatch_rdy_set_sx;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_tagmatch_sent_sx;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_tagmatch_win_sx;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_tagop_match_s1_q;
    logic [1:0]                          mshr_tagop_s1_q[0:`MSHR_ENTRIES_NUM-1];
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_tagop_transfer_s1_q;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_mte_mem;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_tagop_asks_tags;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_rd_owes_tags;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_needs_tags;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_l3_tagfetch_sx7;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_l3_tagwb_sx7;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_tagfetch_pend_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_tagfetch_issued_sx_q;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_snp_tagfetch_s1;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_tagfetch_go_sx;
    logic [1:0]                          mshr_dn_wr_tagop_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_dn_wr_full_q;
    wire                                 mshr_txreq_passthru_sx1;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_tagop_update;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_wuf_tags_free;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_wuf_seq;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_wuf_memwr_s1;
    wire                                 mshr_txreq_wr_match_sx1;

    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_cw_rdy_set_sx;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_cw_sent_sx;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_rsp_busy_wr_sx;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_wrzero_dat_pend_sx_q;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_wrzero_dat_taken_sx;
    logic                                mshr_wrzero_inject_sx;
    logic [`MSHR_ENTRIES_WIDTH-1:0]      mshr_wrzero_inject_idx_sx;
    // The entry owes the Subordinate a System-cache eviction write; held until
    // retire, unlike abf_internal_evict_addr_valid_sx_q, which the hazard CAM
    // hands over to a later same-line request.
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_evict_pending_sx_q;
    logic [chie_pkg::REQ_ADDR_WIDTH-1:`CACHE_BLOCK_OFFSET] mshr_victim_line_sx_q[0:`MSHR_ENTRIES_NUM-1];
    chie_pkg::resp_err_e                 mshr_dn_resperr_s1_q[0:`MSHR_ENTRIES_NUM-1];
    // Sec 9.4.1 (p.9-337, MUST): NDERR "in none or in all data response packets", so
    // the RespErr of an entry's first RN-bound data packet is held for the rest.
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_rd_resperr_held_v_sx_q;
    chie_pkg::resp_err_e                 mshr_rd_resperr_held_sx_q[0:`MSHR_ENTRIES_NUM-1];
    chie_pkg::resp_err_e                 mshr_txdat_rd_resperr_live_sx2;
    logic                                mshr_ns_s1_q[0:`MSHR_ENTRIES_NUM-1];
    chie_pkg::order_e                    mshr_order_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_compack_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_dwt_s2_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_l3dat_sn_sx8_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_neednosnp_sx8_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_l3_entry_vec_sx8_q;
    logic [`MSHR_SNPCNT_WIDTH-1:0]       l3_snp_cnt;
    logic [`MSHR_SNPCNT_WIDTH-1:0]       seq_snp_cnt;
    logic [`RNF_NUM-1:0]                 mshr_snp_bit_sx8_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`RNF_NUM-1:0]                 mshr_compack_owed_rn_sx[0:`MSHR_ENTRIES_NUM-1];
    logic [`RNF_NUM-1:0]                 mshr_snp_compack_block_sx[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_same_line_sx[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_dn_same_line_sx[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_txsnp_compack_hold_sx;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_snpdirect_sx8_q;
    logic [`MSHR_SNPCNT_WIDTH-1:0]       mshr_snpcnt_sx_q[0:`MSHR_ENTRIES_NUM-1];
    chie_pkg::snp_opcode_e               mshr_snpcode_sx8_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_retosrc_sx8_q;
    chie_pkg::resp_state_e               mshr_l3_resp_sx8_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_snprsp_entry_vec_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_wuf_neednosnp_vec_sx8_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_snpdat_entry_vec_s1_q;
    // SS2.10.4 (p.2-136): packets of a transfer counted against its Size and Data_Width.
    logic [opennoc_hnf_pkg::HNF_PKT_CNT_W-1:0] mshr_snpdat_pkts_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_SNPCNT_WIDTH-1:0]       mshr_snp_getnum_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_snp_d_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_snp_ptl_s1_q;
    wire                                 mshr_snpdatptl_s0;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_snp_ptl_set_s1;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_snp_full_line_s1;
    logic [`HNF_PKTS-1:0]                mshr_snp_getid_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_dct_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_dat_entry_vec_s1_q;
    logic [opennoc_hnf_pkg::HNF_PKT_CNT_W-1:0] mshr_dat_rn_pkts_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [opennoc_hnf_pkg::HNF_PKT_CNT_W-1:0] mshr_dat_mem_pkts_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_dat_old_get_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_dat_new_get_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_cancel_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_dat_stop_cb_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_cb_wr_mem_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_rn_dat_get_d_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_get_compack_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_get_compack2_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_get_dbid_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_dbid_entry_vec_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_comp_entry_vec_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_get_comp_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_get_rd_receipt_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_get_retry_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_retry_s1_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_resent_s1_q;
    // Sec 2.11 (p.2-146, MUST): "The transaction that is resent must have the same field
    // values as the original request", Opcode included. The Full/Ptl choice of the write
    // last sent with AllowRetry set is held for its resend.
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_wr_sent_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_wr_ptl_q;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_wr_ptl_live_sx;
    logic [3:0]                          mshr_pcrdtype_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_WIDTH-1:0]      mshr_pcrdtype_cnt_s1_q[0:`MSHR_PCRDTYPE_NUMS-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_dmt_sx8_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_dct_sx8_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        l3_rd_busy_s2_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        l3_fill_busy_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_rd_fill_snp_only_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        l3_rd_rdy_s2_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        l3_fill_rdy_s2_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        l3_fill_data_busy_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_snp_busy_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_txsnp_rdy_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_mem_rd_busy_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_mem_wr_busy_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_mem_rd_rdy_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_mem_wr_rdy_sx_q;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_dn_sent_sx;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_dn_rd_sent_sx;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_dn_wr_sent_sx;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_dn_line_hold_sx;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_rn_data_busy_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_sn_data_busy_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_txdat_rn_rdy_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_txdat_sn_rdy_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_txdat_sn_sent_sx_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_dbid_rdy_s2_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_rd_receipt_rdy_s2_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_comp_rdy_s2_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_comp_busy_s2_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_compack_busy_sx_q;
    chie_pkg::snp_opcode_e               mshr_snpcode_sx7;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshrageq_v_sx2_q;
    logic [`MSHR_ENTRIES_WIDTH-1:0]      mshrageq_mshr_idx_sx2_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshrageq_alloc_entry_ptr_sx1;
    logic                                found_mshrageq_alloc_entry;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshrageq_shift;
    logic                                mshr_dbf_retired_valid_sx2_q;
    logic [`MSHR_ENTRIES_WIDTH-1:0]      mshrageq_mshr_idx_sx1[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_WIDTH-1:0]      rxreq_cam_hazard_idx_s1;
    logic                                found_rxreq_cam_hazard_idx;
    logic [`MSHR_ENTRIES_WIDTH-1:0]      pipe_sleep_idx_sx3;
    logic                                found_pipe_sleep_idx;
    logic [`MSHR_ENTRIES_WIDTH-1:0]      pipe_cam_hazard_idx_sx3;
    logic                                found_pipe_cam_hazard_idx;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_l3hit_sx8_q;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_l3hit_d_sx8_q;
    logic [11:0]                         mshr_dbid_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_dn_dbid_tracetag_s1_q;
    logic [11:0]                         mshr_dwt_dbid_s1_q[0:`MSHR_ENTRIES_NUM-1];
    logic [`MSHR_ENTRIES_WIDTH-1:0]      mshr_txrsp_idx_sx1_q;
    logic                                mshr_retire_busy_sx1_q;
    logic [`MSHR_ENTRIES_WIDTH-1:0]      mshr_retire_min_idx_sx;
    logic                                found_retire_min_idx;
    logic [`MSHR_ENTRIES_WIDTH-1:0]      mshr_retire_oldest_idx_sx;
    logic                                found_retire_oldest_idx;
    logic                                mshr_oldest_is_retire;
    logic                                mshr_l3_seq_min_idx_retire_sx1;
    logic                                mshr_l3_seq_oldest_idx_retire_sx1;
    logic                                mshr_pcrdgrant_frist_s0;
    logic [`MSHR_ENTRIES_NUM-1:0]        txdat_wrap_other_ptr;
    logic                                found_txdat_wrap_other_ptr;
    logic [`MSHR_ENTRIES_WIDTH-1:0]      txdat_wrap_other_idx;
    logic [`MSHR_ENTRIES_NUM-1:0]        txdat_wrap_other_ptr_vector;
    logic [`MSHR_ENTRIES_NUM-1:0]        cpl_wrap_other_ptr;
    logic                                found_cpl_wrap_other_ptr;
    logic [`MSHR_ENTRIES_WIDTH-1:0]      cpl_rob;
    logic [`MSHR_ENTRIES_WIDTH-1:0]      cpl_wrap_other_idx;
    logic [`MSHR_ENTRIES_NUM-1:0]        cpl_wrap_other_ptr_vector;
    logic [`MSHR_ENTRIES_NUM-1:0]        txsnp_wrap_other_ptr;
    logic                                found_txsnp_wrap_other_ptr;
    logic [`MSHR_ENTRIES_WIDTH-1:0]      txsnp_wrap_other_idx;
    logic [`MSHR_ENTRIES_NUM-1:0]        txsnp_wrap_other_ptr_vector;
    logic [`MSHR_ENTRIES_NUM-1:0]        txrsp_wrap_other_ptr;
    logic                                found_txrsp_wrap_other_ptr;
    logic [`MSHR_ENTRIES_WIDTH-1:0]      txrsp_wrap_other_idx;
    logic [`MSHR_ENTRIES_NUM-1:0]        txrsp_wrap_other_ptr_vector;
    logic [`MSHR_ENTRIES_NUM-1:0]        txreq_wrap_other_ptr;
    logic                                found_txreq_wrap_other_ptr;
    logic [`MSHR_ENTRIES_WIDTH-1:0]      txreq_wrap_other_idx;
    logic [`MSHR_ENTRIES_NUM-1:0]        txreq_wrap_other_ptr_vector;
    logic                                mshr_retry_ageq_sel_success;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_retry_rdy_entry_s1_q;
    wire                                 op_rdnosnp;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_rdnosnp_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_rdnosnp_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_rdnosnp_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_rdnosnp_s0_w;
    wire                                 op_ro;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_ro_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_ro_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_ro_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_ro_s0_w;
    wire                                 op_roinv;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_roinv_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_roinv_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_roinv_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_roinv_s0_w;
    wire                                 op_rdnosd;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_rdnosd_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_rdnosd_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_rdnosd_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_rdnosd_s0_w;
    wire                                 op_ru;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_ru_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_ru_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_ru_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_ru_s0_w;
    wire                                 op_rc;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_rc_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_rc_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_rc_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_rc_s0_w;
    wire                                 op_wrnosnpf;
    wire                                 op_wrnosnp;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wrnosnp_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wrnosnp_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wrnosnp_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wrnosnp_s0_w;
    wire                                 op_wrnosnpp;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wrnosnpp_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wrnosnpp_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wrnosnpp_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wrnosnpp_s0_w;
    wire                                 op_wu;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wu_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wu_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wu_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wu_s0_w;
    wire                                 op_wuf;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wuf_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wuf_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wuf_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wuf_s0_w;
    wire                                 op_wup;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wup_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wup_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wup_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wup_s0_w;
    wire                                 op_wb;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wb_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wb_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wb_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wb_s0_w;
    wire                                 op_wc;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wc_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wc_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wc_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_wc_s0_w;
    wire                                 op_we;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_we_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_we_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_we_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_we_s0_w;
    wire                                 op_mu;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_mu_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_mu_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_mu_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_mu_s0_w;
    wire                                 op_cu;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_cu_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_cu_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_cu_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_cu_s0_w;
    wire                                 op_evi;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_evi_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_evi_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_evi_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_evi_s0_w;
    wire                                 op_cs;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_cs_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_cs_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_cs_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_cs_s0_w;
    wire                                 op_ci;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_ci_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_ci_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_ci_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_ci_s0_w;
    wire                                 op_seq;
    wire                                 op_snpq;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_snpq_s1_q;
    logic [`RNF_WIDTH-1:0]               mshr_snpq_rn_q;
    wire  [`RNF_NUM-1:0]                 mshr_snpq_tgt_s1;
    wire  [`MSHR_ENTRIES_NUM-1:0]        mshr_snpq_snp_s1;
    logic                                mshr_snpq_sent_q;
    chie_pkg::resp_state_e               mshr_snpq_resp_q;
    chie_pkg::resp_err_e                 mshr_snpq_resperr_q;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_seq_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_seq_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_seq_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_seq_s0_w;
    wire                                 op_drop;
    wire                                 op_serviced;
    wire                                 op_err;
    wire                                 op_errrd;
    wire                                 op_errwrdat;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_err_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_err_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_err_upd_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_errrd_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_errwrdat_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_dbf_home_fill_entry_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_req_set_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_req_clr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_dct_set_sx8;
    wire                                 mshr_sn_order_set_s1;
    wire                                 mshr_order_owo;
    wire                                 mshr_request_excl;
    wire                                 mshr_excl_or_owo;
    wire                                 mshr_dmt_closed;
    wire                                 mshr_request_order;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_memattr_allocate_s1;
    logic [`MSHR_ENTRIES_NUM-1:0]        mshr_l3_alloc_s1_q;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_alloc_l3rd_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_alloc_memrd_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_alloc_memwr_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_alloc_datbuf_sn_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_alloc_dbid_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_alloc_rd_receipt_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_sep_rd_sx;
    wire                                 mshr_alloc_sep_rd;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_alloc_comp_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_alloc_dmt_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_alloc_dwt_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_alloc_l3fill_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_alloc_snp_s1;
    wire                                 mshr_snprsp_s0;
    wire                                 mshr_snprspfwd_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_snprsp_entry_vec_s0;
    wire [11:0]                          mshr_snprsp_entry_s0;
    wire                                 mshr_snprsp_v_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_snprsp_getone_s0;
    wire                                 mshr_snpdat_s0;
    wire                                 mshr_snpdatfwd_s0;
    wire                                 mshr_snpdat_v_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_snpdat_entry_vec_s0;
    wire [11:0]                          mshr_snpdat_entry_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_snpdat_gettwo_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_snp_d_set_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_snp_d_clr_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_snp_getid_set_s1;
    wire [`HNF_PKTS-1:0]                 mshr_snpdat_pkt_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_snp_getid_clr_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_dct_set_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_dct_clr_s1;
    wire                                 mshr_snp_d_s0;
    wire [1:0]                           mshr_snpdatid_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_l3dat_rn_sx7;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_l3dat_sn_sx7;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_l3_evict_sx7;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_dat_entry_vec_s0;
    wire [11:0]                          mshr_dat_entry_s0;
    wire                                 mshr_dat_v_s0;
    wire                                 mshr_mem_dat_s0;
    wire                                 mshr_rn_dat_s0;
    wire                                 mshr_rn_wrdat_s0;
    wire                                 mshr_cb_dat_s0;
    wire                                 mshr_ncb_dat_s0;
    wire                                 mshr_snp_get_64B_s0;
    wire                                 mshr_rn_dat_getall_s0;
    wire                                 mshr_datcancel_s0;
    wire                                 mshr_set_stop_cb_s0;
    wire                                 mshr_rn_dat_get_i_sc_s0;
    wire                                 mshr_rn_dat_get_i_s0;
    wire                                 mshr_rn_dat_get_uc_s0;
    wire                                 mshr_rn_dat_get_sc_s0;
    chie_pkg::resp_state_e               mshr_data_state_s0;
    wire                                 mshr_rn_dat_get_d_s0;
    wire                                 mshr_rsp_v_s0;
    wire                                 mshr_getrsp_compack_s0;
    wire                                 mshr_getdat_compack_s0;
    wire [11:0]                          mshr_rsp_entry_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_rsp_entry_vec_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_retosrc_entry_vec_sx8;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_seq_snp_s1;
    wire                                 mshr_get_dbid_s0;
    wire                                 mshr_get_comp_s0;
    wire                                 mshr_get_rd_receipt_s0;
    wire                                 mshr_get_retry_s0;
    wire                                 mshr_retry_alloc_s0;
    wire                                 mshr_get_pcrd_s0;
    wire                                 mshr_pcrd_alloc_s0;
    wire [3:0]                           mshr_pcrd_type_get_s0;
    wire [`MSHR_PCRDTYPE_NUMS-1:0]       mshr_pcrdtype_cnt_upd_s1;
    wire [`MSHR_ENTRIES_WIDTH-1:0]       mshr_pcrdtype_cnt_s1[0:`MSHR_PCRDTYPE_NUMS-1];
    wire                                 mshr_l3_dmt_sx7;
    wire [`MSHR_ENTRIES_NUM-1:0]         mshr_snp_dmt_s1;
    // `MSHR_ENTRIES_WIDTH. Named once here rather than truncated at every use.
    // Sec 13.10.5 (p.13-427) makes TxnID 12 bits; an MSHR index is
    wire [`MSHR_ENTRIES_WIDTH-1:0]       mshr_snpdat_entry_idx_s0;
    wire [`MSHR_ENTRIES_WIDTH-1:0]       mshr_dat_entry_idx_s0;
    wire [`MSHR_ENTRIES_WIDTH-1:0]       mshr_txreq_entry_idx_sx1;
    wire                                 mshr_txreq_is_rd_sx1;
    wire                                 mshr_txreq_fwd_sx1;
    wire [`MSHR_ENTRIES_WIDTH-1:0]       mshr_txsnp_entry_idx_sx1;
    assign mshr_snpdat_entry_idx_s0 = mshr_snpdat_entry_s0[`MSHR_ENTRIES_WIDTH-1:0];
    assign mshr_dat_entry_idx_s0    = mshr_dat_entry_s0[`MSHR_ENTRIES_WIDTH-1:0];
    assign mshr_txreq_entry_idx_sx1 = mshr_txreq_txnid_sx1_q[`MSHR_ENTRIES_WIDTH-1:0];
    assign mshr_txsnp_entry_idx_sx1 = mshr_txsnp_txnid_sx1_q[`MSHR_ENTRIES_WIDTH-1:0];
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_snp_memrd_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_snp_getall_s1;

    // Chapter 15 (p.15-468, MUST): the interconnect must "complete all snoop accesses
    // to the interface before it sets SYSCOACK LOW". A fan-out whose count is set but
    // whose responses are not all back is exactly such an access in progress.
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_snp_pending_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_snp_get_64B_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_clr_l3busy_sx7;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_l3_rd_l3fill_sx7;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_l3_replay_sx7;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_all_dat_alloc_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_new_dat_l3fill_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_old_dat_l3fill_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_old_dat_fill_go_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_rd_fill_drop_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_neednosnp_sx7;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_needsnp_sx7;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_l3_memrd_sx7;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_dat_to_rn_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_l3_memwr_sx7;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_l3wb_round_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_snp_memwr_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_wup_memwr_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_snp_rd_l3fill_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_l3_entry_vec_sx7;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_can_retire_entry_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_can_alloc_entry_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]   l3_rd_busy_set_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   l3_rd_busy_clr_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   l3_fill_busy_set_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   l3_fill_busy_clr_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   l3_rd_rdy_set_s2;
    wire [`MSHR_ENTRIES_NUM-1:0]   l3_rd_rdy_clr_s2;
    wire [`MSHR_ENTRIES_NUM-1:0]   l3_fill_rdy_set_s2;
    wire [`MSHR_ENTRIES_NUM-1:0]   l3_fill_rdy_clr_s2;
    wire [`MSHR_ENTRIES_NUM-1:0]   l3_fill_data_busy_set_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   l3_fill_data_busy_clr_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_snp_busy_set_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_snp_busy_clr_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_mem_rd_busy_set_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_mem_rd_busy_clr_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_mem_wr_busy_set_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_mem_cmo_busy_set_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_cmo_leg_comp_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_mem_cmo_busy_clr_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_mem_cmo_rdy_set_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_mem_cmo_rdy_clr_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_cs_comp_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_ci_comp_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_cmo_defer_s1;
    wire                           mshr_txreq_is_cmo_sx1;
    wire                           mshr_txreq_cmo_sep_sx1;
    wire                           mshr_txreq_zero_sx1;
    wire                           mshr_txreq_cw_sx1;
    wire                           mshr_txreq_atm_sx1;
    wire                           mshr_txreq_wr_ptl_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_cw_merge_sent_sx;
    wire                           mshr_txrsp_persist_rsp_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_mem_wr_busy_clr_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_mem_rd_rdy_set_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_mem_rd_rdy_clr_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_mem_wr_rdy_set_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_mem_wr_rdy_clr_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_rn_data_busy_set_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_rn_data_busy_clr_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_sn_data_busy_set_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_sn_data_busy_clr_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_txdat_rn_rdy_set_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_txdat_rn_rdy_clr_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_txdat_sn_rdy_set_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_txdat_sn_owed_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_txdat_sn_sent_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_txdat_sn_rdy_clr_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_dbid_rdy_set_s2;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_dbid_rdy_clr_s2;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_rd_receipt_rdy_set_s2;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_rd_receipt_rdy_clr_s2;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_comp_rdy_set_s2;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_comp_rdy_clr_s2;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_comp_busy_set_s2;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_comp_busy_clr_s2;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_compack_busy_set_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_compack_busy_clr_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_txsnp_rdy_set_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_txsnp_rdy_clr_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_pipeline_busy_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_pipeline_rdy_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_txreq_rdy_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_datbuf_busy_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_txdat_rdy_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_rsp_busy_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_txrsp_rdy_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_entry_busy_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_retire_rdy;
    wire                           mshr_retire_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_resent_entry_vec_s0;
    wire [`MSHR_ENTRIES_WIDTH-1:0] mshr_dbf_retired_idx_sx;
    wire                           mshr_l3_seq_retire_sx;
    wire                           mshr_l3_val_sx7;
    wire                           mshr_txreq_evict_wr_sx1;
    wire                           mshr_txreq_icn_wr_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_home_fill_req_sx;
    logic [`MSHR_ENTRIES_NUM-1:0]  mshr_home_fill_pend_sx_q;
    logic                          mshr_home_fill_pick_valid_sx;
    logic [`MSHR_ENTRIES_WIDTH-1:0] mshr_home_fill_pick_idx_sx;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshrageq_alloc_entry_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshrageq_retire_entry_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshrageq_shift_sx2;
    wire                           ageq_needs_shift_sx2;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshrageq_load_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshrageq_v_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshrageq_flop_en_s1;
    wire [`MSHR_ENTRIES_NUM-1:0]   txreq_wrap_ageq_vec;
    wire [`MSHR_ENTRIES_NUM-1:0]   txreq_wrap_other_vec;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_txreq_entry_vec_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]   txrsp_wrap_ageq_vec;
    wire [`MSHR_ENTRIES_NUM-1:0]   txrsp_wrap_other_vec;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_txrsp_entry_vec_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]   txsnp_wrap_ageq_vec;
    wire [`MSHR_ENTRIES_NUM-1:0]   txsnp_wrap_other_vec;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_txsnp_entry_vec_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]   txdat_wrap_ageq_vec;
    wire [`MSHR_ENTRIES_NUM-1:0]   txdat_wrap_other_vec;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_dbf_rd_entry_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]   cpl_wrap_ageq_vec;
    wire [`MSHR_ENTRIES_NUM-1:0]   cpl_wrap_other_vec;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_l3_entry_vec_sx1;
    wire [`MSHR_ENTRIES_NUM-1:0]   txdat_mshr_clr_dbf_busy_entry_vec_sx3;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_retry_rdy_ageq_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_retry_rdy_vec_s0;
    wire [`MSHR_ENTRIES_NUM-1:0]   mshr_retry_rdy_entry_s0;
    wire                           retry_entry_found;

    //main function
    genvar                         entry;

    //************************************************************************//

    //                mshr allocate s0 stage opcode decode logic

    //************************************************************************//

    assign op_rdnosnp              = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_READNOSNP);
    assign mshr_rdnosnp_set_s0     = {`MSHR_ENTRIES_NUM{op_rdnosnp}} & mshr_can_alloc_entry_s0;
    assign mshr_rdnosnp_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_rdnosnp_upd_sx     = mshr_rdnosnp_set_s0 | mshr_rdnosnp_clr_sx1;
    assign mshr_rdnosnp_s0_w       = mshr_rdnosnp_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_rdnosnp_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_rdnosnp_s1_q[entry] <= 1'b0;
                else if(mshr_rdnosnp_upd_sx[entry] == 1'b1)
                    mshr_rdnosnp_s1_q[entry] <= mshr_rdnosnp_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    assign op_ro              = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_READONCE);
    assign mshr_ro_set_s0     = {`MSHR_ENTRIES_NUM{op_ro}} & mshr_can_alloc_entry_s0;
    assign mshr_ro_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_ro_upd_sx     = mshr_ro_set_s0 | mshr_ro_clr_sx1;
    assign mshr_ro_s0_w       = mshr_ro_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_ro_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_ro_s1_q[entry] <= 1'b0;
                else if(mshr_ro_upd_sx[entry] == 1'b1)
                    mshr_ro_s1_q[entry] <= mshr_ro_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    // ReadOnceCleanInvalid / ReadOnceMakeInvalid: ReadOnce's non-allocating data
    // return with an Invalidating snoop. Sec 4.2.1 (p.4-163, MUST): a Dirty copy
    // the first invalidates "must be written back to memory"; the second
    // (p.4-164) may drop it, and this Home writes both back.
    assign op_roinv           = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_READONCECLEANINVALID)
                              | (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_READONCEMAKEINVALID);
    assign mshr_roinv_set_s0  = {`MSHR_ENTRIES_NUM{op_roinv}} & mshr_can_alloc_entry_s0;
    assign mshr_roinv_clr_sx1 = mshr_can_retire_entry_sx1;
    assign mshr_roinv_upd_sx  = mshr_roinv_set_s0 | mshr_roinv_clr_sx1;
    assign mshr_roinv_s0_w    = mshr_roinv_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_roinv_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_roinv_s1_q[entry] <= 1'b0;
                else if(mshr_roinv_upd_sx[entry] == 1'b1)
                    mshr_roinv_s1_q[entry] <= mshr_roinv_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    assign op_rdnosd              = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_READNOTSHAREDDIRTY);
    assign mshr_rdnosd_set_s0     = {`MSHR_ENTRIES_NUM{op_rdnosd}} & mshr_can_alloc_entry_s0;
    assign mshr_rdnosd_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_rdnosd_upd_sx     = mshr_rdnosd_set_s0 | mshr_rdnosd_clr_sx1;
    assign mshr_rdnosd_s0_w       = mshr_rdnosd_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_rdnosd_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_rdnosd_s1_q[entry] <= 1'b0;
                else if(mshr_rdnosd_upd_sx[entry] == 1'b1)
                    mshr_rdnosd_s1_q[entry] <= mshr_rdnosd_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    assign op_ru              = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_READUNIQUE);
    assign mshr_ru_set_s0     = {`MSHR_ENTRIES_NUM{op_ru}} & mshr_can_alloc_entry_s0;
    assign mshr_ru_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_ru_upd_sx     = mshr_ru_set_s0 | mshr_ru_clr_sx1;
    assign mshr_ru_s0_w       = mshr_ru_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_ru_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_ru_s1_q[entry] <= 1'b0;
                else if(mshr_ru_upd_sx[entry] == 1'b1)
                    mshr_ru_s1_q[entry] <= mshr_ru_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    assign op_rc              = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_READCLEAN);
    assign mshr_rc_set_s0     = {`MSHR_ENTRIES_NUM{op_rc}} & mshr_can_alloc_entry_s0;
    assign mshr_rc_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_rc_upd_sx     = mshr_rc_set_s0 | mshr_rc_clr_sx1;
    assign mshr_rc_s0_w       = mshr_rc_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_rc_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_rc_s1_q[entry] <= 1'b0;
                else if(mshr_rc_upd_sx[entry] == 1'b1)
                    mshr_rc_s1_q[entry] <= mshr_rc_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    assign op_wrnosnpf             = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITENOSNPFULL);
    assign op_wrnosnp              = op_wrnosnpf | op_wrnosnpp;
    assign mshr_wrnosnp_set_s0     = {`MSHR_ENTRIES_NUM{op_wrnosnp}} & mshr_can_alloc_entry_s0;
    assign mshr_wrnosnp_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_wrnosnp_upd_sx     = mshr_wrnosnp_set_s0 | mshr_wrnosnp_clr_sx1;
    assign mshr_wrnosnp_s0_w       = mshr_wrnosnp_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_wrnosnp_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_wrnosnp_s1_q[entry] <= 1'b0;
                else if(mshr_wrnosnp_upd_sx[entry] == 1'b1)
                    mshr_wrnosnp_s1_q[entry] <= mshr_wrnosnp_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    assign op_wrnosnpp             = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITENOSNPPTL);
    assign mshr_wrnosnpp_set_s0     = {`MSHR_ENTRIES_NUM{op_wrnosnpp}} & mshr_can_alloc_entry_s0;
    assign mshr_wrnosnpp_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_wrnosnpp_upd_sx     = mshr_wrnosnpp_set_s0 | mshr_wrnosnpp_clr_sx1;
    assign mshr_wrnosnpp_s0_w       = mshr_wrnosnpp_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_wrnosnpp_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_wrnosnpp_s1_q[entry] <= 1'b0;
                else if(mshr_wrnosnpp_upd_sx[entry] == 1'b1)
                    mshr_wrnosnpp_s1_q[entry] <= mshr_wrnosnpp_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    assign op_wuf             = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITEUNIQUEFULL);
    assign mshr_wuf_set_s0     = {`MSHR_ENTRIES_NUM{op_wuf}} & mshr_can_alloc_entry_s0;
    assign mshr_wuf_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_wuf_upd_sx     = mshr_wuf_set_s0 | mshr_wuf_clr_sx1;
    assign mshr_wuf_s0_w       = mshr_wuf_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_wuf_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_wuf_s1_q[entry] <= 1'b0;
                else if(mshr_wuf_upd_sx[entry] == 1'b1)
                    mshr_wuf_s1_q[entry] <= mshr_wuf_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    assign op_wup              = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITEUNIQUEPTL);
    assign mshr_wup_set_s0     = {`MSHR_ENTRIES_NUM{op_wup}} & mshr_can_alloc_entry_s0;
    assign mshr_wup_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_wup_upd_sx     = mshr_wup_set_s0 | mshr_wup_clr_sx1;
    assign mshr_wup_s0_w       = mshr_wup_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_wup_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_wup_s1_q[entry] <= 1'b0;
                else if(mshr_wup_upd_sx[entry] == 1'b1)
                    mshr_wup_s1_q[entry] <= mshr_wup_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    assign op_wu             = op_wuf | op_wup;
    assign mshr_wu_set_s0     = {`MSHR_ENTRIES_NUM{op_wu}} & mshr_can_alloc_entry_s0;
    assign mshr_wu_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_wu_upd_sx     = mshr_wu_set_s0 | mshr_wu_clr_sx1;
    assign mshr_wu_s0_w       = mshr_wu_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_wu_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_wu_s1_q[entry] <= 1'b0;
                else if(mshr_wu_upd_sx[entry] == 1'b1)
                    mshr_wu_s1_q[entry] <= mshr_wu_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    assign op_wb              = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITEBACKFULL);
    assign mshr_wb_set_s0     = {`MSHR_ENTRIES_NUM{op_wb}} & mshr_can_alloc_entry_s0;
    assign mshr_wb_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_wb_upd_sx     = mshr_wb_set_s0 | mshr_wb_clr_sx1;
    assign mshr_wb_s0_w       = mshr_wb_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_wb_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_wb_s1_q[entry] <= 1'b0;
                else if(mshr_wb_upd_sx[entry] == 1'b1)
                    mshr_wb_s1_q[entry] <= mshr_wb_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    assign op_wc              = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITECLEANFULL);
    assign mshr_wc_set_s0     = {`MSHR_ENTRIES_NUM{op_wc}} & mshr_can_alloc_entry_s0;
    assign mshr_wc_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_wc_upd_sx     = mshr_wc_set_s0 | mshr_wc_clr_sx1;
    assign mshr_wc_s0_w       = mshr_wc_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_wc_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_wc_s1_q[entry] <= 1'b0;
                else if(mshr_wc_upd_sx[entry] == 1'b1)
                    mshr_wc_s1_q[entry] <= mshr_wc_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    // Sec 2.3.2 (p.2-55): "This alternative can be used for WriteEvictOrEvict
    // transactions" -- the CompDBIDResp form WriteEvictFull already takes, which is
    // the Home electing to cache the line. Sec 4.2.3 (p.4-177) makes LikelyShared
    // the initial UC/SC distinction, which changes nothing the Home does with the
    // data; Table 4-24 (p.4-195) gives the CopyBack row no snoop, as for its twin.
    assign op_we              = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITEEVICTFULL)
                              | (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITEEVICTOREVICT);
    assign mshr_we_set_s0     = {`MSHR_ENTRIES_NUM{op_we}} & mshr_can_alloc_entry_s0;
    assign mshr_we_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_we_upd_sx     = mshr_we_set_s0 | mshr_we_clr_sx1;
    assign mshr_we_s0_w       = mshr_we_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_we_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_we_s1_q[entry] <= 1'b0;
                else if(mshr_we_upd_sx[entry] == 1'b1)
                    mshr_we_s1_q[entry] <= mshr_we_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    assign op_mu              = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_MAKEUNIQUE);
    assign mshr_mu_set_s0     = {`MSHR_ENTRIES_NUM{op_mu}} & mshr_can_alloc_entry_s0;
    assign mshr_mu_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_mu_upd_sx     = mshr_mu_set_s0 | mshr_mu_clr_sx1;
    assign mshr_mu_s0_w       = mshr_mu_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_mu_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_mu_s1_q[entry] <= 1'b0;
                else if(mshr_mu_upd_sx[entry] == 1'b1)
                    mshr_mu_s1_q[entry] <= mshr_mu_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    assign op_cu              = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_CLEANUNIQUE);
    assign mshr_cu_set_s0     = {`MSHR_ENTRIES_NUM{op_cu}} & mshr_can_alloc_entry_s0;
    assign mshr_cu_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_cu_upd_sx     = mshr_cu_set_s0 | mshr_cu_clr_sx1;
    assign mshr_cu_s0_w       = mshr_cu_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_cu_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_cu_s1_q[entry] <= 1'b0;
                else if(mshr_cu_upd_sx[entry] == 1'b1)
                    mshr_cu_s1_q[entry] <= mshr_cu_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    assign op_evi              = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_EVICT);
    assign mshr_evi_set_s0     = {`MSHR_ENTRIES_NUM{op_evi}} & mshr_can_alloc_entry_s0;
    assign mshr_evi_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_evi_upd_sx     = mshr_evi_set_s0 | mshr_evi_clr_sx1;
    assign mshr_evi_s0_w       = mshr_evi_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_evi_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_evi_s1_q[entry] <= 1'b0;
                else if(mshr_evi_upd_sx[entry] == 1'b1)
                    mshr_evi_s1_q[entry] <= mshr_evi_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    assign op_cs              = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_CLEANSHARED);
    assign mshr_cs_set_s0     = {`MSHR_ENTRIES_NUM{op_cs}} & mshr_can_alloc_entry_s0;
    assign mshr_cs_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_cs_upd_sx     = mshr_cs_set_s0 | mshr_cs_clr_sx1;
    assign mshr_cs_s0_w       = mshr_cs_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_cs_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_cs_s1_q[entry] <= 1'b0;
                else if(mshr_cs_upd_sx[entry] == 1'b1)
                    mshr_cs_s1_q[entry] <= mshr_cs_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    assign op_ci              = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_CLEANINVALID);
    assign mshr_ci_set_s0     = {`MSHR_ENTRIES_NUM{op_ci}} & mshr_can_alloc_entry_s0;
    assign mshr_ci_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_ci_upd_sx     = mshr_ci_set_s0 | mshr_ci_clr_sx1;
    assign mshr_ci_s0_w       = mshr_ci_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_ci_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_ci_s1_q[entry] <= 1'b0;
                else if(mshr_ci_upd_sx[entry] == 1'b1)
                    mshr_ci_s1_q[entry] <= mshr_ci_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    // The interconnect's own back-invalidation, qualified by the signal
    // hnf_link_rxreq_parse asserts for it -- never by an opcode value, which is a
    // field a Requester drives.
    assign op_seq              = li_mshr_rxreq_seq_s0;
    assign mshr_seq_set_s0     = {`MSHR_ENTRIES_NUM{op_seq}} & mshr_can_alloc_entry_s0;
    assign mshr_seq_clr_sx1    = mshr_can_retire_entry_sx1;
    assign mshr_seq_upd_sx     = mshr_seq_set_s0 | mshr_seq_clr_sx1;
    assign mshr_seq_s0_w       = mshr_seq_set_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_seq_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_seq_s1_q[entry] <= 1'b0;
                else if(mshr_seq_upd_sx[entry] == 1'b1)
                    mshr_seq_s1_q[entry] <= mshr_seq_s0_w[entry];
                else
                    ;
            end
        end
    endgenerate

    // A SnpQuery from the port takes the same internally generated slot, one at a
    // time, and names one Requester interface to snoop.
    assign op_snpq = li_mshr_rxreq_snpq_s0;
    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_snpq_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_snpq_s1_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_snpq_s1_q[entry] <= 1'b0;
                else if(mshr_can_alloc_entry_s0[entry])
                    mshr_snpq_s1_q[entry] <= op_snpq;
                else
                    ;
            end
        end
    endgenerate

    always_ff @(posedge clk or posedge rst)begin : mshr_snpq_rn_q_timing_logic
        if(rst == 1'b1)
            mshr_snpq_rn_q <= {`RNF_WIDTH{1'b0}};
        else if(op_snpq)
            mshr_snpq_rn_q <= snpq_req_rn_s0;
        else
            ;
    end

    // CHI E.b Sec 4.5.1 (p.4-197, MUST): "A completion response is required for all
    // transactions except PCrdReturn and PrefetchTgt." Every request the link admits
    // is therefore classified here; anything outside the serviced set above owes the
    // structural error answer Sec 9.1 (p.9-334) names for "an attempt to use a
    // transaction type that is not supported", with Sec 9.4.4's (p.9-342, MUST)
    // transaction structure intact -- so the class carries its shape (grant, write
    // data, read data) as well as its NDERR.
    assign op_drop      = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_PREFETCHTGT)
                        | (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_PCRDRETURN)
                        | (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_REQLCRDRETURN);
    assign op_serviced  = op_rdnosnp | op_ro | op_roinv | op_rdnosd | op_ru | op_rc
                        | op_wrnosnp | op_wu | op_wb | op_wc | op_we
                        | op_mu | op_cu | op_evi | op_cs | op_ci | op_seq | op_snpq;
    assign op_err       = li_mshr_rxreq_valid_s0 & ~(op_serviced | op_drop);
    // Table 4-6 (p.4-168) / Table 4-8 (p.4-171): a read is completed by CompData, so
    // the error rides on the data response (Table 9-2 p.9-337).
    assign op_errrd     = op_err & (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_READNOSNPSEP);
    // Sec 9.4.4 (p.9-342, MUST) keeps an errored write's data transfer, so a class
    // that owes one grants a DBID and consumes it before completing. Sec 16.1.1
    // (p.16-473, MUST) owes a DVMOp a protocol-compliant answer, and Sec 2.3.7
    // (p.2-76) gives a Sync one DBIDResp, NCBWrData, then Comp.
    assign op_errwrdat  = op_err & (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_DVMOP);

    assign mshr_err_set_s0      = {`MSHR_ENTRIES_NUM{op_err}}      & mshr_can_alloc_entry_s0;
    assign mshr_errrd_set_s0    = {`MSHR_ENTRIES_NUM{op_errrd}}    & mshr_can_alloc_entry_s0;
    assign mshr_errwrdat_set_s0 = {`MSHR_ENTRIES_NUM{op_errwrdat}} & mshr_can_alloc_entry_s0;
    assign mshr_err_clr_sx1     = mshr_can_retire_entry_sx1;
    assign mshr_err_upd_sx      = mshr_err_set_s0 | mshr_err_clr_sx1;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_err_s1_q_timing_logic
                if(rst == 1'b1)begin
                    mshr_err_s1_q[entry]       <= 1'b0;
                    mshr_errrd_s1_q[entry]     <= 1'b0;
                    mshr_errwrdat_s1_q[entry]  <= 1'b0;
                end
                else if(mshr_err_upd_sx[entry] == 1'b1)begin
                    mshr_err_s1_q[entry]       <= mshr_err_set_s0[entry];
                    mshr_errrd_s1_q[entry]     <= mshr_errrd_set_s0[entry];
                    mshr_errwrdat_s1_q[entry]  <= mshr_errwrdat_set_s0[entry];
                end
                else
                    ;
            end
        end
    endgenerate

    //************************************************************************//

    //          mshr allocate s0 stage request fields decode logic

    //************************************************************************//

    assign mshr_req_set_s0      = mshr_can_alloc_entry_s0;
    assign mshr_req_clr_sx1     = mshr_can_retire_entry_sx1;
    // SS12.9.2 (p.12-383, MUST) and SS4.8.3 (p.4-230, MUST): "Forwarding snoops must not
    // be used if the original request requests tags".
    assign mshr_tagop_asks_tags = mshr_tagop_transfer_s1_q | mshr_tagop_match_s1_q;
    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin : mshr_rd_owes_tags_comb_logic
            assign mshr_tagop_match_s1_q[entry]    = (mshr_tagop_s1_q[entry] == chie_pkg::TAGOP_MATCH);
            assign mshr_tagop_transfer_s1_q[entry] = (mshr_tagop_s1_q[entry] == chie_pkg::TAGOP_TRANSFER);
            assign mshr_tagop_update[entry]        = (mshr_tagop_s1_q[entry] == chie_pkg::TAGOP_UPDATE);
            assign mshr_mte_mem[entry]             = opennoc_hnf_pkg::hnf_mte_mem(mshr_memattr_s1_q[entry]);
            // SS12.3 (p.12-374, MUST): a WriteUniqueFull that neither Updates the tags nor
            // targets memory holding them (SS12.1 p.12-372) owes memory no Dirty tags.
            assign mshr_wuf_tags_free[entry] = mshr_tagop_update[entry] | ~mshr_mte_mem[entry];
            assign mshr_wuf_seq[entry]       = mshr_wuf_s1_q[entry] & ~mshr_l3_alloc_s1_q[entry] & ~mshr_wuf_tags_free[entry];
            // SS12.4.1 (p.12-376, MUST): a Transfer or Fetch read is owed its tags.
            assign mshr_rd_owes_tags[entry] = mshr_tagop_asks_tags[entry] & ~mshr_atomic_s1_q[entry] &
                   (mshr_ro_s1_q[entry] | mshr_roinv_s1_q[entry] | mshr_rdnosd_s1_q[entry] |
                    mshr_ru_s1_q[entry] | mshr_rc_s1_q[entry] | mshr_rdnosnp_s1_q[entry]) & mshr_mte_mem[entry];
            // The Home holds the tags a Match it performs needs (SS12.11.1 p.12-386, MUST), and
            // those a WriteUniquePtl Update leaves, which a WriteNoSnpFull Update must carry (SS12.5.2 p.12-379).
            assign mshr_needs_tags[entry]   = mshr_rd_owes_tags[entry] |
                   (((mshr_atomic_s1_q[entry] | mshr_wup_s1_q[entry]) & mshr_tagop_match_s1_q[entry]) |
                    (mshr_wup_s1_q[entry] & mshr_l3_alloc_s1_q[entry] & mshr_tagop_update[entry])) & mshr_mte_mem[entry];
        end
    endgenerate
    // SS16.1 (p.16-470): "When not specified, or set to False, Direct Cache Transfer
    // transactions are not supported", and it is the Home's responsibility to pick the
    // snoop type -- so a Snoopee that declares none is sent the Non-forwarding one.
    assign l3_snp_dct_ok_sx7    = (|l3_snp_bit_sx7_q) & ~(|(l3_snp_bit_sx7_q & ~RNF_DCT_LIST_PARAM[`RNF_NUM-1:0]));
    assign mshr_dct_set_sx8     = {`MSHR_ENTRIES_NUM{(l3_snpdirect_sx7_q & ~l3_hit_sx7_q & l3_snp_dct_ok_sx7)}} & ~mshr_excl_s1_q & ~mshr_tagop_asks_tags & (mshr_ro_s1_q | mshr_rc_s1_q | mshr_rdnosd_s1_q | mshr_ru_s1_q);
    assign mshr_sn_order_set_s1 = (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_READNOSNP | li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_READONCE) && (!li_mshr_rxreq_expcompack_s0);

    always_comb begin : mshr_rxreq_srcid_onehot_s0_comb_logic
        logic [`RNF_NUM*CHIE_NID_WIDTH_PARAM-1:0] alloc_nid_list;
        alloc_nid_list             = RNF_NID_LIST_PARAM;
        mshr_rxreq_srcid_onehot_s0 = {`RNF_NUM{1'b0}};
        for(int r = 0; r < `RNF_NUM; r = r+1)
            if(alloc_nid_list[r*CHIE_NID_WIDTH_PARAM +: CHIE_NID_WIDTH_PARAM] ==
               li_mshr_rxreq_srcid_s0)
                mshr_rxreq_srcid_onehot_s0[r] = 1'b1;
    end

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk)begin : mshr_qos_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_qos_s1_q[entry] <= '0;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_qos_s1_q[entry] <= li_mshr_rxreq_qos_s0;
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_srcid_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)begin
                    mshr_srcid_s1_q[entry]        <= '0;
                    mshr_srcid_onehot_s1_q[entry] <= {`RNF_NUM{1'b0}};
                end
                else if(mshr_req_set_s0[entry] == 1'b1)begin
                    mshr_srcid_s1_q[entry]        <= li_mshr_rxreq_srcid_s0;
                    mshr_srcid_onehot_s1_q[entry] <= mshr_rxreq_srcid_onehot_s0;
                end
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_txnid_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_txnid_s1_q[entry] <= '0;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_txnid_s1_q[entry] <= li_mshr_rxreq_txnid_s0;
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_opcode_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_opcode_s1_q[entry] <= chie_pkg::REQ_REQLCRDRETURN;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_opcode_s1_q[entry] <= li_mshr_rxreq_opcode_s0;
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_size_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_size_s1_q[entry] <= chie_pkg::SIZE_1B;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_size_s1_q[entry] <= li_mshr_rxreq_size_s0;
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_addr_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_addr_s1_q[entry] <= '0;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_addr_s1_q[entry] <= li_mshr_rxreq_addr_s0;
                else
                    ;
            end

            // Sec 11.5.1 (p.11-368, MUST): a component that receives a packet with
            // TraceTag set "must preserve and reflect the value back in any response
            // packet or spawned packet generated in response to the received packet".
            always_ff @(posedge clk)begin : mshr_tracetag_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_tracetag_s1_q[entry] <= '0;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_tracetag_s1_q[entry] <= li_mshr_rxreq_tracetag_s0;
                else
                    ;
            end

            // Sec 11.3.4 (p.11-366, MUST): the MPAM values in a Home to Subordinate
            // request "must be the same as the MPAM values in that request to the Home".
            always_ff @(posedge clk)begin : mshr_mpam_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_mpam_s1_q[entry] <= '0;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_mpam_s1_q[entry] <= li_mshr_rxreq_mpam_s0;
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_rsvdc_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_rsvdc_s1_q[entry] <= '0;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_rsvdc_s1_q[entry] <= li_mshr_rxreq_rsvdc_s0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_atomic_s1_q_timing_logic
                if(rst == 1'b1)begin
                    mshr_atomic_s1_q[entry]   <= 1'b0;
                    mshr_atomicrd_s1_q[entry] <= 1'b0;
                    mshr_endian_s1_q[entry]   <= 1'b0;
                    mshr_snoopme_s1_q[entry]  <= 1'b0;
                    mshr_atomic_op_s1_q[entry] <= chie_pkg::REQ_REQLCRDRETURN;
                end
                else if(mshr_req_clr_sx1[entry] == 1'b1)begin
                    mshr_atomic_s1_q[entry]   <= 1'b0;
                    mshr_atomicrd_s1_q[entry] <= 1'b0;
                    mshr_endian_s1_q[entry]   <= 1'b0;
                    mshr_snoopme_s1_q[entry]  <= 1'b0;
                    mshr_atomic_op_s1_q[entry] <= chie_pkg::REQ_REQLCRDRETURN;
                end
                else if(mshr_req_set_s0[entry] == 1'b1)begin
                    mshr_atomic_s1_q[entry]   <= li_mshr_rxreq_atomic_s0;
                    mshr_atomicrd_s1_q[entry] <= li_mshr_rxreq_atomic_rd_s0;
                    mshr_endian_s1_q[entry]   <= li_mshr_rxreq_endian_s0;
                    mshr_snoopme_s1_q[entry]  <= li_mshr_rxreq_snoopme_s0;
                    mshr_atomic_op_s1_q[entry] <= li_mshr_rxreq_atomic_op_s0;
                end
                else
                    ;
            end

            // Table 7-3 (SS7.5.1 p.7-300): StashNIDValid=0 is "Stash target is not
            // specified", which SS7.4.2 (p.7-299) completes without a stash snoop --
            // and for a WriteUnique*Stash whose line no peer holds Unique, "must not
            // send SnpUniqueStash to any Request Node".
            always_ff @(posedge clk)begin : mshr_stash_tgt_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)begin
                    mshr_stash_v_s1_q[entry]       <= 1'b0;
                    mshr_stash_nid_s1_q[entry]     <= '0;
                    mshr_stash_lpid_s1_q[entry]    <= '0;
                    mshr_stash_snpcode_s1_q[entry] <= chie_pkg::SNP_SNPLCRDRETURN;
                end
                else if(mshr_stash_pull_set_s0[entry] == 1'b1)begin
                    mshr_stash_v_s1_q[entry]       <= 1'b0;
                end
                else if(mshr_req_set_s0[entry] == 1'b1)begin
                    mshr_stash_v_s1_q[entry]       <= li_mshr_rxreq_stashnidvalid_s0;
                    mshr_stash_nid_s1_q[entry]     <= li_mshr_rxreq_stashnid_s0;
                    mshr_stash_lpid_s1_q[entry]    <= {li_mshr_rxreq_stashlpidvalid_s0,
                                                       li_mshr_rxreq_stashlpid_s0};
                    mshr_stash_snpcode_s1_q[entry] <= li_mshr_rxreq_stash_snpcode_s0;
                end
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_stash_pull_s1_q_timing_logic
                if(rst == 1'b1)begin
                    mshr_stash_pull_s1_q[entry]       <= 1'b0;
                    mshr_stash_pull_srcid_s1_q[entry] <= '0;
                    mshr_stash_pull_txnid_s1_q[entry] <= '0;
                    mshr_stash_pull_rd_s1_q[entry]    <= chie_pkg::REQ_REQLCRDRETURN;
                end
                else if(mshr_req_clr_sx1[entry] == 1'b1)begin
                    mshr_stash_pull_s1_q[entry]       <= 1'b0;
                    mshr_stash_pull_srcid_s1_q[entry] <= '0;
                    mshr_stash_pull_txnid_s1_q[entry] <= '0;
                    mshr_stash_pull_rd_s1_q[entry]    <= chie_pkg::REQ_REQLCRDRETURN;
                end
                else if(mshr_stash_pull_set_s0[entry] == 1'b1)begin
                    mshr_stash_pull_s1_q[entry]       <= 1'b1;
                    // SS2.6 step 6 (p.2-110): the data response's "TgtID is set to the
                    // same value as the SrcID of the Snoop response" and its "TxnID is
                    // set to the same value as the DBID of the Snoop response".
                    mshr_stash_pull_srcid_s1_q[entry] <= mshr_stash_pull_on_rsp_s0[entry] ? li_mshr_rxrsp_srcid_s0
                                                                                         : li_mshr_rxdat_srcid_s0;
                    mshr_stash_pull_txnid_s1_q[entry] <= mshr_stash_pull_on_rsp_s0[entry] ? li_mshr_rxrsp_dbid_s0
                                                                                         : li_mshr_rxdat_dbid_s0;
                    mshr_stash_pull_rd_s1_q[entry]    <= opennoc_hnf_pkg::hnf_stash_pull_read_of(
                                                             mshr_stash_snpcode_s1_q[entry]);
                end
                else
                    ;
            end

            // Sec 11.5.1 (p.11-368, MUST): a TraceTag "set in every received packet" is
            // reflected in the response. The Data Pull is the Stash target's whole Snoop
            // response (SS7.1.1 p.7-295), so its read data is traced only if every packet
            // of that response was. The entry snoops the target once, so every snoop
            // response it gets from the target is that response.
            always_ff @(posedge clk or posedge rst)begin : mshr_stash_pull_tracetag_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_stash_pull_tracetag_s1_q[entry] <= 1'b0;
                else if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_stash_pull_tracetag_s1_q[entry] <= 1'b0;
                else if(mshr_stash_pull_set_s0[entry] == 1'b1)
                    mshr_stash_pull_tracetag_s1_q[entry] <= mshr_stash_pull_on_rsp_s0[entry] ?
                                                            li_mshr_rxrsp_tracetag_s0 : li_mshr_rxdat_tracetag_s0;
                else if(mshr_stash_pull_s1_q[entry] & mshr_snpdat_entry_vec_s0[entry] &
                        (li_mshr_rxdat_srcid_s0 == mshr_stash_nid_s1_q[entry]))
                    mshr_stash_pull_tracetag_s1_q[entry] <= mshr_stash_pull_tracetag_s1_q[entry] & li_mshr_rxdat_tracetag_s0;
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_stash_sep_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_stash_sep_s1_q[entry] <= 1'b0;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_stash_sep_s1_q[entry] <= li_mshr_rxreq_stash_sep_s0;
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_wrzero_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_wrzero_s1_q[entry] <= 1'b0;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_wrzero_s1_q[entry] <= li_mshr_rxreq_wrzero_s0;
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_cw_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_cw_s1_q[entry] <= 1'b0;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_cw_s1_q[entry] <= li_mshr_rxreq_cw_s0;
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_cw_merge_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1) begin
                    mshr_cw_merge_s1_q[entry] <= 1'b0;
                    mshr_atm_fwd_s1_q[entry]  <= 1'b0;
                end
                else if(mshr_req_set_s0[entry] == 1'b1) begin
                    mshr_cw_merge_s1_q[entry] <= li_mshr_rxreq_cw_merge_s0;
                    mshr_atm_fwd_s1_q[entry]  <= li_mshr_rxreq_atm_fwd_s0;
                end
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_atm_fwd_rd_done_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_atm_fwd_rd_done_sx_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_atm_fwd_rd_done_sx_q[entry] <= 1'b0;
                else if(mshr_dat_to_rn_s1[entry] & mshr_atm_fwd_s1_q[entry])
                    mshr_atm_fwd_rd_done_sx_q[entry] <= 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_l3_alloc_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_l3_alloc_s1_q[entry] <= 1'b0;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_l3_alloc_s1_q[entry] <= li_mshr_rxreq_l3_alloc_s0;
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_snpsel_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)begin
                    mshr_rdshared_s1_q[entry] <= 1'b0;
                    mshr_prefunq_s1_q[entry]  <= 1'b0;
                end
                else if(mshr_req_set_s0[entry] == 1'b1)begin
                    mshr_rdshared_s1_q[entry] <= li_mshr_rxreq_rdshared_s0;
                    mshr_prefunq_s1_q[entry]  <= li_mshr_rxreq_prefunq_s0;
                end
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_dn_cmo_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)begin
                    mshr_dn_cmo_s1_q[entry]      <= 1'b0;
                    mshr_dn_cmo_op_s1_q[entry]   <= chie_pkg::REQ_REQLCRDRETURN;
                    mshr_persist_rsp_s1_q[entry] <= 1'b0;
                end
                else if(mshr_req_set_s0[entry] == 1'b1)begin
                    mshr_dn_cmo_s1_q[entry]      <= li_mshr_rxreq_dn_cmo_s0;
                    mshr_dn_cmo_op_s1_q[entry]   <= li_mshr_rxreq_dn_cmo_op_s0;
                    mshr_persist_rsp_s1_q[entry] <= li_mshr_rxreq_persist_rsp_s0;
                end
                else
                    ;
            end

            // Sec 13.10.7 (p.13-418): the PGroupID occupies the request's LPID bits
            // and the response's DBID bits, and Sec 2.5.6 (p.2-89, MUST) has the
            // Completer "reflect back PGroupID in the Persist and CompPersist".
            always_ff @(posedge clk)begin : mshr_pgroupid_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_pgroupid_s1_q[entry] <= '0;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_pgroupid_s1_q[entry] <= li_mshr_rxreq_lpid_s0;
                else
                    ;
            end

            // SS13.10.40 (p.13-435) puts the TagGroupID in the LPID bits, which
            // mshr_pgroupid_s1_q already holds.
            always_ff @(posedge clk)begin : mshr_tagop_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_tagop_s1_q[entry] <= chie_pkg::TAGOP_INVALID;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_tagop_s1_q[entry]        <= li_mshr_rxreq_tagop_s0;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_evict_pending_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_evict_pending_sx_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_evict_pending_sx_q[entry] <= 1'b0;
                else if(mshr_l3_evict_sx7[entry])
                    mshr_evict_pending_sx_q[entry] <= 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_victim_line_sx_q_timing_logic
                if(mshr_l3_evict_sx7[entry])
                    mshr_victim_line_sx_q[entry] <= l3_evict_addr_sx7_q[chie_pkg::REQ_ADDR_WIDTH-1:`CACHE_BLOCK_OFFSET];
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_rd_resperr_held_sx_q_timing_logic
                if(rst == 1'b1) begin
                    mshr_rd_resperr_held_v_sx_q[entry] <= 1'b0;
                    mshr_rd_resperr_held_sx_q[entry]   <= chie_pkg::RESP_ERR_NORM_OK;
                end
                else if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_rd_resperr_held_v_sx_q[entry] <= 1'b0;
                else if(txdat_mshr_rd_sent_sx2 && txdat_mshr_rd_to_rn_sx2 &&
                        (txdat_mshr_rd_idx_sx2 == entry) &&
                        !mshr_rd_resperr_held_v_sx_q[entry]) begin
                    mshr_rd_resperr_held_v_sx_q[entry] <= 1'b1;
                    mshr_rd_resperr_held_sx_q[entry]   <= mshr_txdat_resperr_sx2;
                end
                else
                    ;
            end

            // Sec 9.1 (p.9-334, MUST): "The Home is required to pass-back the NDERR
            // in the response to the Requester." The bit is sticky from whichever
            // inbound flit reported it until the entry retires.
            always_ff @(posedge clk or posedge rst)begin : mshr_dn_resperr_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_dn_resperr_s1_q[entry] <= chie_pkg::RESP_ERR_NORM_OK;
                else if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_dn_resperr_s1_q[entry] <= chie_pkg::RESP_ERR_NORM_OK;
                else if(mshr_rsp_entry_vec_s0[entry] && li_mshr_rxrsp_resperr_s0[1])
                    mshr_dn_resperr_s1_q[entry] <= li_mshr_rxrsp_resperr_s0;
                else if(mshr_dat_entry_vec_s0[entry] && li_mshr_rxdat_resperr_s0[1])
                    mshr_dn_resperr_s1_q[entry] <= li_mshr_rxdat_resperr_s0;
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_ns_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_ns_s1_q[entry] <= 1'b0;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_ns_s1_q[entry] <= li_mshr_rxreq_ns_s0;
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_order_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_order_s1_q[entry] <= chie_pkg::ORDER_NONE;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_order_s1_q[entry] <= li_mshr_rxreq_order_s0;
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_memattr_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_memattr_s1_q[entry] <= '0;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_memattr_s1_q[entry] <= li_mshr_rxreq_memattr_s0;
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_excl_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_excl_s1_q[entry] <= 1'b0;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_excl_s1_q[entry] <= li_mshr_rxreq_excl_s0;
                else
                    ;
            end
            always_ff @(posedge clk)begin : mshr_excl_noexok_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_excl_noexok_s1_q[entry] <= 1'b0;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_excl_noexok_s1_q[entry] <= li_mshr_rxreq_excl_noexok_s0;
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_compack_s1_q_timing_logic
                if(mshr_req_clr_sx1[entry] == 1'b1)
                    mshr_compack_s1_q[entry] <= 1'b0;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_compack_s1_q[entry] <= li_mshr_rxreq_expcompack_s0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_sn_order_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_sn_order_s1_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_sn_order_s1_q[entry] <= 1'b0;
                else if(mshr_can_alloc_entry_s0[entry] && mshr_sn_order_set_s1)
                    mshr_sn_order_s1_q[entry] <= 1'b1;
                else
                    ;
            end
        end
    endgenerate

    // SS2.3.1 (p.2-46) flow 4 in place of DMT: RespSepData from this Home, ReadNoSnpSep
    // to the Subordinate. Unordered reads only, as the bypass elects it.
    generate
        for(entry=0; entry<`MSHR_ENTRIES_NUM; entry=entry+1) begin : mshr_sep_rd_logic
            assign mshr_sep_rd_sx[entry] = HNF_SEP_RESP_EN_PARAM & mshr_dmt_sx8_q[entry] &
                                           (mshr_tagop_s1_q[entry] == chie_pkg::TAGOP_INVALID) &
                                           (mshr_order_s1_q[entry] == chie_pkg::ORDER_NONE);
        end
    endgenerate

    //************************************************************************//

    //                   mshr allocate s1 stage decode logic

    //************************************************************************//

    assign mshr_order_owo           = (mshr_order_s1_q[mshr_entry_idx_alloc_s1_q] == 2'b10) & (mshr_compack_s1_q[mshr_entry_idx_alloc_s1_q] == 1'b1);
    assign mshr_request_excl        = (mshr_excl_s1_q[mshr_entry_idx_alloc_s1_q] == 1'b1);
    assign mshr_excl_or_owo         = (mshr_order_owo) | (mshr_request_excl);
    assign mshr_dmt_closed          = !opennoc_hnf_pkg::hnf_dmt_permitted(mshr_order_s1_q[mshr_entry_idx_alloc_s1_q], mshr_compack_s1_q[mshr_entry_idx_alloc_s1_q]) | (mshr_request_excl);
    assign mshr_request_order       = opennoc_hnf_pkg::hnf_ordered(mshr_order_s1_q[mshr_entry_idx_alloc_s1_q]);

    assign mshr_memattr_allocate_s1 = (mshr_can_alloc_entry_s1_q) & ({`MSHR_ENTRIES_NUM{mshr_l3_alloc_s1_q[mshr_entry_idx_alloc_s1_q]}});
    // Table 4-16 (p.4-181) leaves the Requester Invalid after a WriteBackFull, so
    // the Home owes the Snoop Filter that bit however it treats the data -- and a
    // pipeline pass is the only thing that clears it. The fill pass below is the
    // Allocate HINT's business (Sec 2.9.3 p.2-128) and is skipped when the write
    // data is cancelled, so WriteBackFull takes a LOOKUP pass unconditionally,
    // exactly as WriteUnique (mshr_wu_s1_q) does. WriteCleanFull is NOT here:
    // Table 4-16 leaves that Requester holding the line, so its bit must survive.
    assign mshr_alloc_l3rd_s1       = (mshr_can_alloc_entry_s1_q) & (mshr_ro_s1_q | mshr_roinv_s1_q | mshr_rdnosd_s1_q | mshr_ru_s1_q | mshr_rc_s1_q | mshr_wu_s1_q | mshr_mu_s1_q | mshr_cu_s1_q | mshr_evi_s1_q | mshr_cs_s1_q | mshr_ci_s1_q | mshr_wb_s1_q);
    assign mshr_alloc_l3fill_s1     = (mshr_can_alloc_entry_s1_q) & (((mshr_wu_s1_q | mshr_wb_s1_q) & mshr_memattr_allocate_s1) | (mshr_we_s1_q));
    // Table 15-1 (p.15-468, MUST): with no interface in Coherency Connect or Enabled no RN
    // cache holds coherent data and no new Snoop request may be generated, so a Snoop Filter
    // back-invalidation's fan-out is empty and it owes no snoop to wait on. SS4.4.2 (p.4-196)
    // only permits the spontaneous snoop, so completing with none is the correct behaviour.
    assign mshr_seq_snp_s1          = mshr_seq_s1_q & {`MSHR_ENTRIES_NUM{|sysco_snp_gen_en}};
    // The same Table 15-1 (p.15-468, MUST) rule for the one interface a SnpQuery names.
    assign mshr_snpq_tgt_s1         = (`RNF_NUM'(1) << mshr_snpq_rn_q) & sysco_snp_gen_en;
    assign mshr_snpq_snp_s1         = mshr_snpq_s1_q & {`MSHR_ENTRIES_NUM{|mshr_snpq_tgt_s1}};
    assign mshr_alloc_snp_s1        = (mshr_can_alloc_entry_s1_q) & (mshr_ro_s1_q | mshr_roinv_s1_q | mshr_rdnosd_s1_q | mshr_ru_s1_q | mshr_rc_s1_q | mshr_wu_s1_q | mshr_mu_s1_q | mshr_cu_s1_q | mshr_evi_s1_q | mshr_cs_s1_q | mshr_ci_s1_q | mshr_seq_snp_s1 | mshr_snpq_snp_s1);
    assign mshr_alloc_memrd_s1      = (mshr_can_alloc_entry_s1_q) & (mshr_rdnosnp_s1_q);
    assign mshr_alloc_memwr_s1      = (mshr_can_alloc_entry_s1_q) & (mshr_wrnosnp_s1_q | (mshr_wu_s1_q & ~mshr_wup_s1_q & ~mshr_memattr_allocate_s1 & ~mshr_wuf_seq));
    assign mshr_alloc_datbuf_sn_s1  = (mshr_can_alloc_entry_s1_q) & ((({`MSHR_ENTRIES_NUM{mshr_excl_or_owo}} | mshr_wrzero_s1_q | mshr_atm_fwd_s1_q) & mshr_wrnosnp_s1_q) | (mshr_wc_s1_q) | ((mshr_wb_s1_q) & ~mshr_memattr_allocate_s1) | (mshr_wuf_s1_q & ~mshr_memattr_allocate_s1 & ({`MSHR_ENTRIES_NUM{mshr_order_owo}} | mshr_wrzero_s1_q | mshr_wuf_seq | mshr_stash_v_s1_q)));
    // Sec 4.2.2 (p.4-171, MUST) has a persistent CMO's completion reach the Point of
    // Persistence first, a CMO this Home passes on completes on the Subordinate's Comp,
    // and one owed a CompPersist answers with that -- each on the deferred slot instead of here.
    assign mshr_cmo_defer_s1        = mshr_dn_cmo_s1_q | mshr_persist_rsp_s1_q;
    assign mshr_cs_comp_s1          = mshr_cs_s1_q & ~mshr_cmo_defer_s1;
    assign mshr_ci_comp_s1          = mshr_ci_s1_q & ~mshr_cmo_defer_s1;
    // Table 4-40 (SS4.7.4 p.4-219): an AtomicLoad, AtomicSwap or AtomicCompare
    // completes with "DBIDResp + CompData_I", so it owes no Comp of its own.
    assign mshr_alloc_comp_s1       = (mshr_can_alloc_entry_s1_q) & ~mshr_atomicrd_s1_q & (mshr_wrnosnp_s1_q | mshr_wb_s1_q | mshr_wc_s1_q | mshr_we_s1_q | mshr_cu_s1_q | mshr_cs_comp_s1 | mshr_ci_comp_s1 | mshr_mu_s1_q | mshr_evi_s1_q | mshr_wu_s1_q | (mshr_err_s1_q & ~mshr_errrd_s1_q));
    assign mshr_alloc_dbid_s1       = (mshr_can_alloc_entry_s1_q) & (mshr_wrnosnp_s1_q | mshr_wu_s1_q | mshr_wb_s1_q | mshr_wc_s1_q | mshr_we_s1_q | mshr_errwrdat_s1_q);
    // A ReadNoSnp taking separate responses owes its RespSepData at acceptance, as the bypass's.
    assign mshr_alloc_sep_rd        = HNF_SEP_RESP_EN_PARAM & ~mshr_dmt_closed &
                                      (mshr_order_s1_q[mshr_entry_idx_alloc_s1_q] == chie_pkg::ORDER_NONE) &
                                      (mshr_tagop_s1_q[mshr_entry_idx_alloc_s1_q] == chie_pkg::TAGOP_INVALID);
    assign mshr_alloc_rd_receipt_s1 = (mshr_can_alloc_entry_s1_q) & (({`MSHR_ENTRIES_NUM{mshr_request_order}} & (mshr_ro_s1_q | mshr_roinv_s1_q | mshr_rdnosnp_s1_q)) |
                                                                      ({`MSHR_ENTRIES_NUM{mshr_alloc_sep_rd}} & mshr_rdnosnp_s1_q));
    assign mshr_alloc_dmt_s1        = (mshr_can_alloc_entry_s1_q) & ((mshr_rdnosnp_s1_q | mshr_ro_s1_q) & (~{`MSHR_ENTRIES_NUM{mshr_dmt_closed}}));
    // Sec 4.2.3 (p.4-176, MUST): DWT "is never permitted" for a Write Zero, whose
    // line the Home sources itself -- so it relays that line downstream and holds
    // the buffer entry until it has, the way an Exclusive or OWO write does. So does a
    // stash write with a Stash target, as hnf_mshr_bypass decides.
    assign mshr_alloc_dwt_s1        = (mshr_can_alloc_entry_s1_q) & ((mshr_wrnosnp_s1_q | (mshr_wuf_s1_q & ~mshr_stash_v_s1_q & ~mshr_memattr_allocate_s1 & mshr_wuf_tags_free)) & ~mshr_wrzero_s1_q & ~mshr_atm_fwd_s1_q & ~{`MSHR_ENTRIES_NUM{mshr_order_owo}} & ~{`MSHR_ENTRIES_NUM{mshr_request_excl}});

    //************************************************************************//

    //                       mshr snp dat/rsp channel decode logic

    //************************************************************************//

    //snprsp decode
    assign mshr_snprsp_s0       = (li_mshr_rxrsp_opcode_s0 == chie_pkg::RSP_SNPRESP);
    assign mshr_snprspfwd_s0    = (li_mshr_rxrsp_opcode_s0 == chie_pkg::RSP_SNPRESPFWDED);
    assign mshr_snprsp_v_s0     = li_mshr_rxrsp_valid_s0 & (mshr_snprsp_s0 | mshr_snprspfwd_s0);
    assign mshr_snprsp_entry_s0 = li_mshr_rxrsp_txnid_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin:snprsp_entry_comb_logic
            assign mshr_snprsp_entry_vec_s0[entry] = ((mshr_snprsp_entry_s0 == entry) & (mshr_snprsp_v_s0))? 1'b1:1'b0;
            assign mshr_snprsp_getone_s0[entry] = ((mshr_snprsp_entry_s0 == entry) & (mshr_snprsp_v_s0))? 1'b1:1'b0;
        end
    endgenerate

    always_ff @(posedge clk or posedge rst)begin : mshr_snprsp_entry_vec_s1_q_timing_logic
        if(rst ==  1'b1)
            mshr_snprsp_entry_vec_s1_q <= {`MSHR_ENTRIES_NUM{1'b0}};
        else
            mshr_snprsp_entry_vec_s1_q <= mshr_snprsp_entry_vec_s0;
    end

    // SS7.1.1 (p.7-295): a Stash target's Snoop response may "also act as a Read
    // request for the associated cache line". SS13.10.33 (p.13-433) puts DataPull in
    // the FwdState slot on RSP and the DataSource slot on DAT, so it arrives on
    // whichever channel answered. SS2.6 step 6 (p.2-110) and SS2.5.9 (p.2-90) then
    // fix what the Home owes: the read data goes to the responder under the DBID it
    // nominated. Only the named target's response can carry one -- SS4.3 (p.4-191,
    // MUST) sends the stash snoop to one RN-F only.
    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin:stash_pull_set_comb_logic
            // The target's one Snoop response is on RXRSP: another snoopee may answer on
            // RXRSP while the target answers on RXDAT, so the channel is chosen by SrcID.
            assign mshr_stash_pull_on_rsp_s0[entry] = mshr_snprsp_entry_vec_s0[entry] &
                                                      (li_mshr_rxrsp_srcid_s0 == mshr_stash_nid_s1_q[entry]);
            // Only the answer to a Stash snoop carries DataPull. In a data response to any
            // other snoop the bits are DataSource (SS13.10.54 p.13-441), and the target of
            // a Stash request gets another snoop when its line is queued for
            // back-invalidation -- mshr_stash_bit_sx8_q is empty then.
            assign mshr_stash_pull_set_s0[entry] =
                   mshr_stash_v_s1_q[entry] & ~mshr_stash_pull_s1_q[entry] & (|mshr_stash_bit_sx8_q[entry]) &
                   ((mshr_snprsp_entry_vec_s0[entry] &
                     opennoc_hnf_pkg::hnf_data_pull(li_mshr_rxrsp_fwdstate_s0) &
                     (li_mshr_rxrsp_srcid_s0 == mshr_stash_nid_s1_q[entry])) |
                    (mshr_snpdat_entry_vec_s0[entry] &
                     opennoc_hnf_pkg::hnf_data_pull(li_mshr_rxdat_fwdstate_s0[2:0]) &
                     (li_mshr_rxdat_srcid_s0 == mshr_stash_nid_s1_q[entry])));
        end
    endgenerate

    //snpdat decode
    assign mshr_snpdat_s0       = (li_mshr_rxdat_opcode_s0 == chie_pkg::DAT_SNPRESPDATA);
    assign mshr_snpdatfwd_s0    = (li_mshr_rxdat_opcode_s0 == chie_pkg::DAT_SNPRESPDATAFWDED);
    // Sec 4.5.3 (p.4-201): a UDP Snoopee answers every snoop but SnpMakeInvalid
    // with SnpRespDataPtl, and Tables 4-52/4-53/4-54 (p.4-233..4-236) make it the
    // ONLY response a UDP Snoopee may give a forwarding snoop -- so it counts
    // toward the fan-out exactly as the other two data responses do.
    assign mshr_snpdatptl_s0    = (li_mshr_rxdat_opcode_s0 == chie_pkg::DAT_SNPRESPDATAPTL);
    assign mshr_snpdat_v_s0     = li_mshr_rxdat_valid_s0 & (mshr_snpdat_s0 | mshr_snpdatfwd_s0 | mshr_snpdatptl_s0);
    assign mshr_snp_d_s0        = li_mshr_rxdat_resp_s0[3-1];
    assign mshr_snpdat_entry_s0 = li_mshr_rxdat_txnid_s0;
    assign mshr_snpdatid_s0     = li_mshr_rxdat_dataid_s0;
    assign mshr_snpdat_pkt_s0   = `HNF_PKTS'(1) << chie_pkg::pkt_of_dataid(mshr_snpdatid_s0);
    assign mshr_snp_get_64B_s0  = mshr_snpdat_v_s0 & (&(mshr_snp_getid_s1_q[mshr_snpdat_entry_idx_s0] | mshr_snpdat_pkt_s0));

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin : mshr_snp_decode_comb_logic

            assign mshr_snpdat_entry_vec_s0[entry] = (mshr_snpdat_entry_s0 == entry) & (mshr_snpdat_v_s0);
            // The last packet of a Snoop response's 64-byte line.
            assign mshr_snpdat_gettwo_s0[entry]    = mshr_snpdat_entry_vec_s0[entry] &
                                                     (mshr_snpdat_pkts_s1_q[entry] == opennoc_hnf_pkg::HNF_PKT_CNT_W'(`HNF_PKTS - 1));
            assign mshr_snp_d_set_s1[entry]        = (mshr_snpdat_entry_vec_s0[entry] & mshr_snp_d_s0) ? 1'b1 : 1'b0;
            assign mshr_snp_ptl_set_s1[entry]      = (mshr_snpdat_entry_vec_s0[entry] & mshr_snpdatptl_s0);
            assign mshr_snp_d_clr_s1[entry]        = (mshr_can_retire_entry_sx1[entry]);
            assign mshr_snp_getid_set_s1[entry]    = mshr_snpdat_entry_vec_s0[entry];
            assign mshr_snp_getid_clr_s1[entry]    = (mshr_can_retire_entry_sx1[entry]);
            assign mshr_dct_set_s1[entry]          = (mshr_snpdat_entry_vec_s0[entry] & mshr_snpdatfwd_s0) ||
                   (mshr_snprsp_entry_vec_s0[entry] & mshr_snprspfwd_s0);
            assign mshr_dct_clr_s1[entry]          = (mshr_can_retire_entry_sx1[entry]);
            // SS5.1.5 (p.5-251) Fig 5-6: a read that still owes a merge has its memory
            // data returned to the HOME, which merges and sends -- so it is never a DMT.
            // mshr_snp_getid_s1_q is the snoop data buffered for this entry; with none,
            // memory is the whole answer.
            assign mshr_snp_dmt_s1[entry]          = (mshr_snp_memrd_s1[entry] & mshr_ru_s1_q[entry] &
                   ~(|mshr_snp_getid_s1_q[entry]));
            assign mshr_snp_getall_s1[entry]       = ((mshr_snp_getnum_s1_q[entry] == mshr_snpcnt_sx_q[entry]) & (mshr_snpcnt_sx_q[entry] != {`MSHR_SNPCNT_WIDTH{1'b0}}));
            assign mshr_snp_pending_sx[entry]      = (mshr_snpcnt_sx_q[entry] != {`MSHR_SNPCNT_WIDTH{1'b0}}) & ~mshr_snp_getall_s1[entry];
            assign mshr_snp_get_64B_s1[entry]      = &mshr_snp_getid_s1_q[entry];
            // Every data packet arrived, AND every byte in them is valid. Sec 2.10.3
            // (p.2-135) lets SnpRespDataPtl assert "any combination of byte enables",
            // all of them included -- so the opcode alone does not say whether the
            // line is whole; the accumulated byte enables do. Where it is not,
            // Sec 5.1.5 (p.5-251) has the Home read memory and merge rather than
            // treat the Snoop response as the whole line.
            // SS12.9.1 (p.12-383, MUST): the Home obtains the tags a Snoop response lacks.
            assign mshr_snp_full_line_s1[entry]    = (mshr_snp_get_64B_s1[entry] &
                                                      (~mshr_snp_ptl_s1_q[entry] | dbf_mshr_be_full_sx[entry]) &
                                                      (dbf_mshr_tags_full_sx[entry] | ~mshr_needs_tags[entry]));
            // Sec 2.5.2 (p.2-87, MUST) bounds TxnID reuse by what is outstanding, and
            // one MSHR entry is one downstream TxnID -- so the post-snoop fetch does
            // not arm while this entry's own downstream read is still in flight.
            assign mshr_snp_memrd_s1[entry]        = (mshr_snp_getall_s1[entry] & ~mshr_mem_rd_busy_sx_q[entry] & ~mshr_l3hit_sx8_q[entry] & ~mshr_dct_s1_q[entry] & ~mshr_snp_full_line_s1[entry] & (mshr_snprsp_entry_vec_s1_q[entry] | mshr_snpdat_entry_vec_s1_q[entry]) & (mshr_ro_s1_q[entry] | mshr_roinv_s1_q[entry] |
                    mshr_ru_s1_q[entry] | mshr_rdnosd_s1_q[entry] | mshr_rc_s1_q[entry] | (mshr_wup_s1_q[entry] & mshr_l3_alloc_s1_q[entry])));
            // SS12.3 (p.12-374, MUST): Dirty tags a Snoopee passed are written back or passed on.
            // SS2.5.2 (p.2-87): one TxnID, one write. A Dirty L3 line of a request that also
            // snoops is written when the round ends, with the snooped data where that is Dirty.
            assign mshr_l3wb_round_s1[entry]       = (mshr_cu_s1_q[entry] | mshr_cs_s1_q[entry] | mshr_ci_s1_q[entry] | mshr_ru_s1_q[entry] | mshr_mu_s1_q[entry]);
            assign mshr_snp_memwr_s1[entry]        = (mshr_snp_getall_s1[entry] & mshr_snp_get_64B_s1[entry] & mshr_snp_d_s1_q[entry] & (mshr_cu_s1_q[entry] | mshr_cs_s1_q[entry] | mshr_ci_s1_q[entry] | mshr_seq_s1_q[entry] | mshr_ro_s1_q[entry] | mshr_roinv_s1_q[entry] |
                                                      (mshr_mu_s1_q[entry] & ~mshr_tagop_update[entry]) |
                                                      (mshr_ru_s1_q[entry] & ~mshr_rd_owes_tags[entry] & dbf_mshr_tags_dirty_sx[entry]))) |
                   (mshr_l3wb_round_s1[entry] & mshr_snp_getall_s1[entry] & mshr_l3dat_sn_sx8_q[entry]);
            assign mshr_wuf_memwr_s1[entry]        = (mshr_wuf_seq[entry] & mshr_snp_getall_s1[entry] & (mshr_snpdat_entry_vec_s1_q[entry] | mshr_snprsp_entry_vec_s1_q[entry]));
            assign mshr_wup_memwr_s1[entry]        = (mshr_wup_s1_q[entry] & ~mshr_l3_alloc_s1_q[entry] & (mshr_snp_getall_s1[entry] & (mshr_snpdat_entry_vec_s1_q[entry] | mshr_snprsp_entry_vec_s1_q[entry])));
            assign mshr_snp_rd_l3fill_s1[entry]    = (mshr_snp_full_line_s1[entry] & mshr_snpdat_entry_vec_s1_q[entry] & (mshr_rdnosd_s1_q[entry] | mshr_rc_s1_q[entry]));
            assign mshr_retry_rdy_vec_s0[entry]    = ((mshr_pcrdtype_s1_q[entry] == mshr_pcrd_type_get_s0) & mshr_pcrd_alloc_s0 & mshr_get_retry_s1_q[entry]);
            assign mshr_retry_rdy_ageq_s0[entry]   = (mshrageq_v_sx2_q[0] & (mshrageq_mshr_idx_sx2_q[0] == entry) & mshr_retry_rdy_vec_s0[entry]);
        end
    endgenerate

    poll_with_start_entry #(
                             .ENTRIES_NUM ( `MSHR_ENTRIES_NUM )
                         )
                         retry_entry_find (
                             .entry_vec      ( mshr_retry_rdy_vec_s0     ),
                             .start_entry    ( mshr_retry_rdy_entry_s1_q ),
                             .entry_ptr_sel  ( mshr_retry_rdy_entry_s0   ),
                             .found          ( retry_entry_found         )
                         );

    always_comb begin
        mshr_retry_ageq_sel_success = 1'b0;
        if(|mshr_retry_rdy_ageq_s0)begin
            mshr_retry_ageq_sel_success = 1'b1;
        end
    end

    assign mshr_resent_entry_vec_s0 = mshr_retry_ageq_sel_success? mshr_retry_rdy_ageq_s0 : retry_entry_found? mshr_retry_rdy_entry_s0 : {`MSHR_ENTRIES_NUM{1'b0}};

    always_ff @(posedge clk or posedge rst) begin
        if(rst == 1'b1)begin
            mshr_retry_rdy_entry_s1_q <= {{(`MSHR_ENTRIES_NUM-1){1'b0}},{1'b1}};
        end
        else if(retry_entry_found & ~mshr_retry_ageq_sel_success)begin
            mshr_retry_rdy_entry_s1_q <= mshr_retry_rdy_entry_s0;
        end
    end

    always_ff @(posedge clk or posedge rst)begin : mshr_snpdat_entry_vec_s1_q_timing_logic
        if(rst ==  1'b1)
            mshr_snpdat_entry_vec_s1_q <= {`MSHR_ENTRIES_NUM{1'b0}};
        else
            mshr_snpdat_entry_vec_s1_q <= mshr_snpdat_entry_vec_s0;
    end

    generate
        for (entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin : mshr_snpdat_pkts_s1_q_timing_logic
            always_ff @(posedge clk or posedge rst)begin
                if (rst == 1'b1)
                    mshr_snpdat_pkts_s1_q[entry] <= '0;
                else if (mshr_snpdat_gettwo_s0[entry])
                    mshr_snpdat_pkts_s1_q[entry] <= '0;
                else if (mshr_snpdat_entry_vec_s0[entry])
                    mshr_snpdat_pkts_s1_q[entry] <= mshr_snpdat_pkts_s1_q[entry] + 1'b1;
                else
                    ;
            end
        end
    endgenerate

    generate
        for (entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin : mshr_snp_getnum_s1_q_timing_logic
            always_ff @(posedge clk or posedge rst)begin
                if(rst == 1'b1)
                    mshr_snp_getnum_s1_q[entry] <= {`MSHR_SNPCNT_WIDTH{1'b0}};
                // The Data Pull's cache pass reloads mshr_snpcnt_sx_q with its own
                // fan-out, which is empty -- so the count of responses gathered has to
                // start again with it, or the two never agree and everything gated on
                // "the snoop round is done" stays shut for the rest of the entry.
                else if(mshr_stash_pull_go_sx[entry])
                    mshr_snp_getnum_s1_q[entry] <= {`MSHR_SNPCNT_WIDTH{1'b0}};
                else if(mshr_snpdat_gettwo_s0[entry] && mshr_snprsp_getone_s0[entry])
                    mshr_snp_getnum_s1_q[entry] <= (mshr_snp_getnum_s1_q[entry] + 2'b10);
                else if (mshr_snpdat_gettwo_s0[entry] || mshr_snprsp_getone_s0[entry])
                    mshr_snp_getnum_s1_q[entry] <= (mshr_snp_getnum_s1_q[entry] + 2'b01);
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_snp_getnum_s1_q[entry] <= {`MSHR_SNPCNT_WIDTH{1'b0}};
                else
                    ;
            end
        end
    endgenerate

    generate
        for (entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin : mshr_dct_s1_qtiming_logic
            always_ff @(posedge clk or posedge rst)begin
                if(rst == 1'b1)
                    mshr_dct_s1_q[entry] <= 1'b0;
                else if(mshr_dct_set_s1[entry])
                    mshr_dct_s1_q[entry] <= 1'b1;
                else if(mshr_dct_clr_s1[entry])
                    mshr_dct_s1_q[entry] <= 1'b0;
            end
        end
    endgenerate

    generate
        for (entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin : mshr_snp_d_s1_q_timing_logic
            always_ff @(posedge clk or posedge rst)begin
                if(rst == 1'b1)
                    mshr_snp_d_s1_q[entry] <= 1'b0;
                else if(mshr_snp_d_clr_s1[entry])
                    mshr_snp_d_s1_q[entry] <= 1'b0;
                else if(mshr_snp_d_set_s1[entry])
                    mshr_snp_d_s1_q[entry] <= 1'b1;
                else
                    ;
            end
        end
    endgenerate

    generate
        for (entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin : mshr_snp_ptl_s1_q_timing_logic
            always_ff @(posedge clk or posedge rst)begin
                if(rst == 1'b1)
                    mshr_snp_ptl_s1_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_snp_ptl_s1_q[entry] <= 1'b0;
                else if(mshr_snp_ptl_set_s1[entry])
                    mshr_snp_ptl_s1_q[entry] <= 1'b1;
                else
                    ;
            end
        end
    endgenerate

    generate
        for (entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin : mshr_snp_getid_s1_q_timing_logic
            always_ff @(posedge clk or posedge rst)begin
                if(rst == 1'b1)
                    mshr_snp_getid_s1_q[entry] <= '0;
                else if(mshr_snp_getid_clr_s1[entry])
                    mshr_snp_getid_s1_q[entry] <= '0;
                else if(mshr_snp_getid_set_s1[entry])
                    mshr_snp_getid_s1_q[entry] <= mshr_snp_getid_s1_q[entry] | mshr_snpdat_pkt_s0;
                else
                    ;
            end
        end
    endgenerate

    always_comb begin:mshr_pcrdgrant_frist_s0_comb_logic
        mshr_pcrdgrant_frist_s0 = mshr_pcrd_alloc_s0;
        for (int i = 0;i<`MSHR_ENTRIES_NUM;i=i+1)begin
            if(mshr_pcrd_alloc_s0 && (mshr_pcrdtype_s1_q[i] == mshr_pcrd_type_get_s0) && (mshr_get_retry_s1_q[i]))
                mshr_pcrdgrant_frist_s0 = 1'b0;
            else
                mshr_pcrdgrant_frist_s0 = mshr_pcrdgrant_frist_s0;
        end
    end

    //************************************************************************//

    //                       mshr dat channel decode logic

    //************************************************************************//

    assign mshr_dat_v_s0           = li_mshr_rxdat_valid_s0;
    // The write-data event a Write Zero raises for itself carries no flit, so it
    // names its own entry and delivers the whole line at once.
    assign mshr_dat_entry_s0       = li_mshr_rxdat_valid_s0 ? li_mshr_rxdat_txnid_s0
                                                            : 12'(mshr_wrzero_inject_idx_sx);
    assign mshr_getdat_compack_s0  = (li_mshr_rxdat_opcode_s0 == chie_pkg::DAT_NCBWRDATACOMPACK);
    assign mshr_mem_dat_s0         = mshr_dat_v_s0 & (li_mshr_rxdat_opcode_s0 == chie_pkg::DAT_COMPDATA);
    assign mshr_cb_dat_s0          = mshr_dat_v_s0 & (li_mshr_rxdat_opcode_s0 == chie_pkg::DAT_COPYBACKWRDATA);
    assign mshr_ncb_dat_s0         = mshr_dat_v_s0 & (li_mshr_rxdat_opcode_s0 == chie_pkg::DAT_NCBWRDATACOMPACK | li_mshr_rxdat_opcode_s0 == chie_pkg::DAT_NONCOPYBACKWRDATA);
    assign mshr_rn_wrdat_s0        = mshr_cb_dat_s0 | mshr_ncb_dat_s0 | mshr_datcancel_s0;
    assign mshr_rn_dat_s0          = mshr_rn_wrdat_s0 | mshr_wrzero_inject_sx;
    assign mshr_rn_dat_getall_s0   = (((int'(mshr_dat_rn_pkts_s1_q[mshr_dat_entry_idx_s0]) + 1) >=
                                        chie_pkg::pkts_of_size(mshr_size_s1_q[mshr_dat_entry_idx_s0])) & mshr_rn_wrdat_s0)
                                   | mshr_wrzero_inject_sx;
    assign mshr_datcancel_s0       = mshr_dat_v_s0 & (li_mshr_rxdat_opcode_s0 == chie_pkg::DAT_WRITEDATACANCEL);
    assign mshr_set_stop_cb_s0     = mshr_rn_dat_s0 & ((mshr_rn_dat_get_i_sc_s0 & (mshr_wb_s1_q[mshr_dat_entry_idx_s0] | mshr_we_s1_q[mshr_dat_entry_idx_s0])) |
            ((mshr_rn_dat_get_i_sc_s0 | mshr_rn_dat_get_uc_s0) & mshr_wc_s1_q[mshr_dat_entry_idx_s0]) |
            (mshr_wb_s1_q[mshr_dat_entry_idx_s0] & ~mshr_l3_alloc_s1_q[mshr_dat_entry_idx_s0] & mshr_rn_dat_get_uc_s0));
    assign mshr_data_state_s0      = li_mshr_rxdat_valid_s0? li_mshr_rxdat_resp_s0:chie_pkg::RESP_I;
    assign mshr_rn_dat_get_i_s0    = mshr_rn_dat_s0 & (mshr_data_state_s0 == chie_pkg::RESP_I);
    assign mshr_rn_dat_get_uc_s0   = mshr_rn_dat_s0 & (mshr_data_state_s0 == chie_pkg::RESP_UC_UD);
    // Table 4-27 (p.4-200): CopyBackWrData_UD_PD and _SD_PD both pass responsibility for memory.
    assign mshr_rn_dat_get_d_s0    = (mshr_rn_dat_s0 & (mshr_data_state_s0 inside {chie_pkg::RESP_UC_PD, chie_pkg::RESP_SD_PD})) | ((mshr_ncb_dat_s0 | mshr_wrzero_inject_sx) & mshr_wu_s1_q[mshr_dat_entry_idx_s0] & mshr_l3_alloc_s1_q[mshr_dat_entry_idx_s0]);
    assign mshr_rn_dat_get_sc_s0   = mshr_rn_dat_s0 & (mshr_data_state_s0 == chie_pkg::RESP_SC);
    assign mshr_rn_dat_get_i_sc_s0 = mshr_rn_dat_get_i_s0 | mshr_rn_dat_get_sc_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin : mshr_dat_decode_comb_logic

            assign mshr_dat_entry_vec_s0[entry]  = (mshr_dat_entry_s0 == entry) & (mshr_mem_dat_s0 | mshr_rn_dat_s0);
            // SS4.5.3 (p.4-201): a Snoopee's Pass Dirty hands the Home the line's memory
            // responsibility, so the merge waits for every Snoop response -- also when
            // the write itself was cancelled. SS2.5.2 (p.2-87, MUST): an L3 hit's tag
            // fetch holds the entry until its last packet, which sets dat_old_get.
            assign mshr_all_dat_alloc_s1[entry]  = (mshr_dat_new_get_s1_q[entry]) &
                   (mshr_dat_entry_vec_s1_q[entry] | mshr_snpdat_entry_vec_s1_q[entry] | mshr_snprsp_entry_vec_s1_q[entry] | mshr_l3_entry_vec_sx8_q[entry]) &
                   (mshr_dat_old_get_s1_q[entry] | (mshr_l3hit_sx8_q[entry] & ~mshr_tagfetch_pend_sx_q[entry] & ~mshr_tagfetch_issued_sx_q[entry] &
                                                    ~mshr_l3_tagfetch_sx7[entry])) &
                   (mshr_snp_getall_s1[entry] | mshr_neednosnp_sx8_q[entry]) &
                   mshr_wup_s1_q[entry] & mshr_l3_alloc_s1_q[entry] &
                   // SS7.1.1 (p.7-295): the Data Pull is a read of its own, after the write's fill. Its lookup must not
                   // complete the merge again, which would end the pull's memory read before its data or RetryAck.
                   ~mshr_stash_pull_issued_sx_q[entry];
            assign mshr_dat_to_rn_s1[entry]      = ((mshr_dat_old_get_s1_q[entry] |
                                                     ((int'(mshr_dat_mem_pkts_s1_q[entry]) >= chie_pkg::pkts_of_size(mshr_size_s1_q[entry])) &
                                                      (mshr_size_s1_q[entry] != chie_pkg::SIZE_64B))) & (mshr_snp_getnum_s1_q[entry] == mshr_snpcnt_sx_q[entry]) &
                                                    (mshr_dat_entry_vec_s1_q[entry] | mshr_snpdat_entry_vec_s1_q[entry] | mshr_snprsp_entry_vec_s1_q[entry]) & !mshr_dct_s1_q[entry] &
                                                    (mshr_rdnosnp_s1_q[entry] | mshr_ro_s1_q[entry] | mshr_roinv_s1_q[entry] | mshr_ru_s1_q[entry] | mshr_rc_s1_q[entry] | mshr_rdnosd_s1_q[entry] |
                                                     // SS2.3.9 (p.2-83): one CompData; the Requester's own write data arrives later.
                                                     (mshr_atm_fwd_s1_q[entry] & mshr_atomicrd_s1_q[entry] & ~mshr_atm_fwd_rd_done_sx_q[entry]) |
                                                     (mshr_stash_pull_s1_q[entry] & mshr_stash_pull_issued_sx_q[entry])));
            assign mshr_new_dat_l3fill_s1[entry] = (mshr_dat_new_get_s1_q[entry] & (mshr_dat_entry_vec_s1_q[entry]) & (((mshr_wb_s1_q[entry]) & mshr_l3_alloc_s1_q[entry]) |
                                                    mshr_we_s1_q[entry])) |
                   // SS12.3 (p.12-374, MUST): a write not Updating the tags waits for the Dirty ones snooped.
                   (mshr_dat_new_get_s1_q[entry] & (mshr_dat_entry_vec_s1_q[entry] | mshr_l3_entry_vec_sx8_q[entry] |
                                                    ((mshr_snpdat_entry_vec_s1_q[entry] | mshr_snprsp_entry_vec_s1_q[entry]) & ~mshr_tagop_update[entry])) &
                    (!l3_rd_busy_s2_q[entry]) & ((mshr_wu_s1_q[entry] & ~mshr_wup_s1_q[entry]) & mshr_l3_alloc_s1_q[entry]) &
                    (mshr_tagop_update[entry] | mshr_snp_getall_s1[entry] | mshr_neednosnp_sx8_q[entry]));
            assign mshr_old_dat_l3fill_s1[entry] = mshr_dat_old_get_s1_q[entry] & (mshr_ro_s1_q[entry] | mshr_roinv_s1_q[entry] | mshr_rc_s1_q[entry] | mshr_rdnosd_s1_q[entry]) & (mshr_snp_getnum_s1_q[entry] == mshr_snpcnt_sx_q[entry]);
        end
    endgenerate

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_dat_entry_vec_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_dat_entry_vec_s1_q[entry] <= 1'b0;
                else if(mshr_dat_entry_vec_s0[entry])
                    mshr_dat_entry_vec_s1_q[entry] <= 1'b1;
                else
                    mshr_dat_entry_vec_s1_q[entry] <= 1'b0;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_cancel_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_cancel_s1_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_cancel_s1_q[entry] <= 1'b0;
                else if(mshr_dat_entry_vec_s0[entry] && mshr_datcancel_s0)
                    mshr_cancel_s1_q[entry] <= 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_dat_stop_cb_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_dat_stop_cb_s1_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_dat_stop_cb_s1_q[entry] <= 1'b0;
                else if(mshr_set_stop_cb_s0 && mshr_dat_entry_vec_s0[entry] && mshr_rn_dat_getall_s0)
                    mshr_dat_stop_cb_s1_q[entry] <= 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst) begin: mshr_dat_mem_pkts_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_dat_mem_pkts_s1_q[entry] <= '0;
                // SS7.1.1 (p.7-295): the Data Pull is a Read of its own, so its memory data is counted from zero.
                else if(mshr_can_retire_entry_sx1[entry] | mshr_stash_pull_go_sx[entry])
                    mshr_dat_mem_pkts_s1_q[entry] <= '0;
                else if(mshr_dat_entry_vec_s0[entry] && mshr_mem_dat_s0 &&
                        (mshr_dat_mem_pkts_s1_q[entry] != opennoc_hnf_pkg::HNF_PKT_CNT_W'(`HNF_PKTS)))
                    mshr_dat_mem_pkts_s1_q[entry] <= mshr_dat_mem_pkts_s1_q[entry] + 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst) begin: mshr_dat_old_get_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_dat_old_get_s1_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry] | mshr_stash_pull_go_sx[entry])
                    mshr_dat_old_get_s1_q[entry] <= 1'b0;
                else if(mshr_dat_entry_vec_s0[entry] && mshr_mem_dat_s0)
                    mshr_dat_old_get_s1_q[entry] <= (int'(mshr_dat_mem_pkts_s1_q[entry]) + 1 == `HNF_PKTS);
                // Sec 5.1.5 (p.5-251): where the Snoop response leaves bytes
                // invalid the Home "waits for the data response from memory, merges
                // the partial Snoop response data ... and sends the resultant data
                // to the Requester" -- so holding the whole line is a property of
                // the accumulated byte enables, not of the last packet arriving.
                else if((mshr_snpdat_entry_vec_s0[entry]) & mshr_snp_get_64B_s0 & dbf_mshr_be_full_s0 &
                        (dbf_mshr_tags_full_s0 | ~mshr_needs_tags[entry] | (mshr_wup_s1_q[entry] & ~mshr_l3_alloc_s1_q[entry])))
                    mshr_dat_old_get_s1_q[entry] <= 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst) begin: mshr_dat_rn_pkts_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_dat_rn_pkts_s1_q[entry] <= '0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_dat_rn_pkts_s1_q[entry] <= '0;
                else if(mshr_dat_entry_vec_s0[entry] && mshr_rn_dat_s0 &&
                        (mshr_dat_rn_pkts_s1_q[entry] != opennoc_hnf_pkg::HNF_PKT_CNT_W'(`HNF_PKTS)))
                    mshr_dat_rn_pkts_s1_q[entry] <= mshr_dat_rn_pkts_s1_q[entry] + 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst) begin: mshr_dat_new_get_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_dat_new_get_s1_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_dat_new_get_s1_q[entry] <= 1'b0;
                else if(mshr_dat_entry_vec_s0[entry] && mshr_rn_dat_s0)
                    mshr_dat_new_get_s1_q[entry] <= mshr_rn_dat_getall_s0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst) begin: mshr_cb_wr_mem_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_cb_wr_mem_s1_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_cb_wr_mem_s1_q[entry] <= 1'b0;
                else if(mshr_dat_entry_vec_s0[entry] && mshr_rn_dat_s0)
                    mshr_cb_wr_mem_s1_q[entry] <= mshr_rn_dat_getall_s0 & mshr_rn_dat_get_d_s0 & ((mshr_wb_s1_q[entry] & (~mshr_l3_alloc_s1_q[entry])) | (mshr_wc_s1_q[entry]));
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst) begin: mshr_rn_dat_get_d_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_rn_dat_get_d_s1_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_rn_dat_get_d_s1_q[entry] <= 1'b0;
                else if(mshr_dat_entry_vec_s0[entry] && mshr_rn_dat_s0)
                    mshr_rn_dat_get_d_s1_q[entry] <= mshr_rn_dat_get_d_s0;
                else
                    ;
            end
        end
    endgenerate

    //************************************************************************//

    //                        mshr rsp channel decode logic

    //************************************************************************//

    //rsp flit decode
    assign mshr_rsp_v_s0         = li_mshr_rxrsp_valid_s0;
    assign mshr_rsp_entry_s0     = li_mshr_rxrsp_txnid_s0;
    assign mshr_pcrd_type_get_s0 = li_mshr_rxrsp_pcrdtype_s0;

    //opcode decode
    assign mshr_getrsp_compack_s0 = (li_mshr_rxrsp_opcode_s0 == chie_pkg::RSP_COMPACK);
    assign mshr_get_dbid_s0       = (li_mshr_rxrsp_opcode_s0 == chie_pkg::RSP_COMPDBIDRESP | li_mshr_rxrsp_opcode_s0 == chie_pkg::RSP_DBIDRESP);
    assign mshr_get_comp_s0       = (li_mshr_rxrsp_opcode_s0 == chie_pkg::RSP_COMPDBIDRESP | li_mshr_rxrsp_opcode_s0 == chie_pkg::RSP_COMP);
    assign mshr_get_rd_receipt_s0 = (li_mshr_rxrsp_opcode_s0 == chie_pkg::RSP_READRECEIPT);
    assign mshr_get_retry_s0      = (li_mshr_rxrsp_opcode_s0 == chie_pkg::RSP_RETRYACK);
    assign mshr_get_pcrd_s0       = (li_mshr_rxrsp_opcode_s0 == chie_pkg::RSP_PCRDGRANT);
    assign mshr_retry_alloc_s0    = mshr_rsp_v_s0 & mshr_get_retry_s0;
    assign mshr_pcrd_alloc_s0     = mshr_rsp_v_s0 & mshr_get_pcrd_s0;

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin : mshr_rsp_entry_vec_s0_comb_logic
            assign mshr_rsp_entry_vec_s0[entry]      = (mshr_rsp_entry_s0 == entry) & mshr_rsp_v_s0;
            assign mshr_retosrc_entry_vec_sx8[entry] = (mshr_ro_s1_q[entry] & ~l3_snpdirect_sx7_q) ||
                   (mshr_roinv_s1_q[entry] & ~l3_hit_sx7_q) ||
                   (mshr_ru_s1_q[entry] & ~l3_snpdirect_sx7_q & ~l3_hit_sx7_q) ||
                   (mshr_rdnosd_s1_q[entry]) ||
                   (mshr_rc_s1_q[entry]) ||
                   (mshr_wup_s1_q[entry] & mshr_l3_alloc_s1_q[entry] & ~l3_hit_sx7_q);
        end
    endgenerate

    generate
        for (entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_get_comp_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_get_comp_s1_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry] | mshr_stash_pull_go_sx[entry])
                    mshr_get_comp_s1_q[entry] <= 1'b0;
                else if(mshr_rsp_entry_vec_s0[entry] && mshr_get_comp_s0)
                    mshr_get_comp_s1_q[entry] <= 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_dbid_entry_vec_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_dbid_entry_vec_s1_q[entry] <= 1'b0;
                else if(mshr_rsp_entry_vec_s0[entry])
                    mshr_dbid_entry_vec_s1_q[entry] <= mshr_get_dbid_s0;
                else
                    mshr_dbid_entry_vec_s1_q[entry] <= 1'b0;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_comp_entry_vec_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_comp_entry_vec_s1_q[entry] <= 1'b0;
                else if(mshr_rsp_entry_vec_s0[entry])
                    mshr_comp_entry_vec_s1_q[entry] <= mshr_get_comp_s0;
                else
                    mshr_comp_entry_vec_s1_q[entry] <= 1'b0;
            end

            // SS2.3.2 (p.2-58): the CMO leg of a Combined Write completes on its own CompCMO.
            always_ff @(posedge clk or posedge rst)begin : mshr_compcmo_entry_vec_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_compcmo_entry_vec_s1_q[entry] <= 1'b0;
                else
                    mshr_compcmo_entry_vec_s1_q[entry] <= mshr_rsp_entry_vec_s0[entry] &
                                                          (li_mshr_rxrsp_opcode_s0 == chie_pkg::RSP_COMPCMO);
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_get_retry_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_get_retry_s1_q[entry] <= 1'b0;
                else if(mshr_rsp_entry_vec_s0[entry] && mshr_get_retry_s0 && (mshr_pcrdtype_cnt_s1_q[mshr_pcrd_type_get_s0] == {`MSHR_ENTRIES_WIDTH{1'b0}}))
                    mshr_get_retry_s1_q[entry] <= 1'b1;
                else if(mshr_resent_entry_vec_s0[entry])
                    mshr_get_retry_s1_q[entry] <= 1'b0;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_retry_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_retry_s1_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry] || mshr_l3_evict_sx7[entry])
                    mshr_retry_s1_q[entry] <= 1'b0;
                else if (mshr_retry_alloc_s0 && mshr_rsp_entry_vec_s0[entry])
                    mshr_retry_s1_q[entry] <= (mshr_pcrdtype_cnt_s1_q[mshr_pcrd_type_get_s0] != {`MSHR_ENTRIES_WIDTH{1'b0}});
                else if(mshr_resent_entry_vec_s0[entry])
                    mshr_retry_s1_q[entry] <= 1'b1;
                // SS2.11 (p.2-145, MUST): the credit is spent by the resend, so a later request of the
                // same entry is a first attempt again.
                else if(txreq_mshr_won_sx1 & mshr_txreq_entry_vec_sx1[entry])
                    mshr_retry_s1_q[entry] <= 1'b0;
            end
        end
    endgenerate

    generate
        for (entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            // A first attempt leaves either through the bypass, Ptl exactly for a WriteNoSnpPtl
            // (hnf_mshr_bypass tx_wrnosnpptl_s1), or through the MSHR path below.
            assign mshr_wr_ptl_live_sx[entry] = mshr_wup_s1_q[entry] | mshr_wrnosnpp_s1_q[entry] | ~dbf_mshr_be_full_sx[entry];
            always_ff @(posedge clk or posedge rst)begin : mshr_wr_ptl_q_timing_logic
                if(rst == 1'b1) begin
                    mshr_wr_sent_q[entry] <= 1'b0;
                    mshr_wr_ptl_q[entry]  <= 1'b0;
                end
                else if(mshr_can_retire_entry_sx1[entry] || mshr_l3_evict_sx7[entry])
                    mshr_wr_sent_q[entry] <= 1'b0;
                else if(mshr_alloc_memwr_s1[entry] & ~txreq_mshr_bypass_lost_s1 & ~excl_fail_s1) begin
                    mshr_wr_sent_q[entry] <= 1'b1;
                    mshr_wr_ptl_q[entry]  <= mshr_wrnosnpp_s1_q[entry];
                end
                else if(txreq_mshr_won_sx1 & mshr_txreq_entry_vec_sx1[entry] & ~mshr_txreq_is_cmo_sx1 &
                        ~mshr_txreq_is_rd_sx1 & mshr_txreq_allowretry_sx1) begin
                    mshr_wr_sent_q[entry] <= 1'b1;
                    mshr_wr_ptl_q[entry]  <= mshr_wr_ptl_live_sx[entry];
                end
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_resent_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_resent_s1_q[entry] <= 1'b0;
                else if (mshr_rsp_entry_vec_s0[entry] && mshr_get_retry_s0)
                    mshr_resent_s1_q[entry] <= (mshr_pcrdtype_cnt_s1_q[mshr_pcrd_type_get_s0] != {`MSHR_ENTRIES_WIDTH{1'b0}});
                else if(mshr_resent_entry_vec_s0[entry])
                    mshr_resent_s1_q[entry] <= 1'b1;
                else
                    mshr_resent_s1_q[entry] <= 1'b0;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_get_compack_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_get_compack_s1_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_get_compack_s1_q[entry] <= 1'b0;
                else if(mshr_rsp_entry_vec_s0[entry] && mshr_getrsp_compack_s0)
                    mshr_get_compack_s1_q[entry] <= 1'b1;
                else if(mshr_dat_entry_vec_s0[entry] && mshr_getdat_compack_s0)
                    mshr_get_compack_s1_q[entry] <= 1'b1;
                else
                    ;
            end

            // A second CompAck on this entry's DBID: a Stash write with ExpCompAck whose target pulls the
            // line owes the Requester's CompAck (SS2.6.3) and the Stash target's (Table 2-8) on one DBID.
            always_ff @(posedge clk or posedge rst)begin : mshr_get_compack2_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_get_compack2_s1_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_get_compack2_s1_q[entry] <= 1'b0;
                else if((mshr_rsp_entry_vec_s0[entry] && mshr_getrsp_compack_s0) &&
                        (mshr_get_compack_s1_q[entry] || (mshr_dat_entry_vec_s0[entry] && mshr_getdat_compack_s0)))
                    mshr_get_compack2_s1_q[entry] <= 1'b1;
                else if((mshr_dat_entry_vec_s0[entry] && mshr_getdat_compack_s0) && mshr_get_compack_s1_q[entry])
                    mshr_get_compack2_s1_q[entry] <= 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_get_dbid_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_get_dbid_s1_q[entry] <= 1'b0;
                else if(mshr_rsp_entry_vec_s0[entry] && mshr_get_dbid_s0)
                    mshr_get_dbid_s1_q[entry] <= 1'b1;
                // SS2.3.2: the DBID belongs to the write it answered, which is complete
                // when the Data Pull starts.
                else if(mshr_can_retire_entry_sx1[entry] | mshr_stash_pull_go_sx[entry])
                    mshr_get_dbid_s1_q[entry] <= 1'b0;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_dbid_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_dbid_s1_q[entry] <= '0;
                else if(mshr_rsp_entry_vec_s0[entry] && mshr_get_dbid_s0)
                    mshr_dbid_s1_q[entry] <= li_mshr_rxrsp_dbid_s0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_dbid_s1_q[entry] <= '0;
            end

            // Sec 11.5.1 (p.11-368, MUST): the write data answers the Subordinate's
            // DBIDResp or CompDBIDResp, so it reflects that packet's TraceTag. One
            // downstream write is outstanding per entry, so the latest one is the one.
            always_ff @(posedge clk or posedge rst)begin : mshr_dn_dbid_tracetag_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_dn_dbid_tracetag_s1_q[entry] <= 1'b0;
                else if(mshr_rsp_entry_vec_s0[entry] && mshr_get_dbid_s0)
                    mshr_dn_dbid_tracetag_s1_q[entry] <= li_mshr_rxrsp_tracetag_s0;
                else if(mshr_can_retire_entry_sx1[entry] | mshr_stash_pull_go_sx[entry])
                    mshr_dn_dbid_tracetag_s1_q[entry] <= 1'b0;
            end

            // Under DWT the Subordinate grants the buffer, and Table 13-21
            // (p.13-430) addresses its DBIDResp to ReturnNID/ReturnTxnID -- the
            // Requester -- so this Home never sees it. The Subordinate's Comp
            // does come here (Table 3-1 p.3-153) and carries the same DBID that
            // Sec 2.5.9 (p.2-90, MUST) obliges it to repeat, which is the only
            // place the Home can learn the value its own Comp must echo.
            always_ff @(posedge clk or posedge rst)begin : mshr_dwt_dbid_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_dwt_dbid_s1_q[entry] <= '0;
                else if(mshr_rsp_entry_vec_s0[entry] && mshr_get_comp_s0 && mshr_dwt_s2_q[entry])
                    mshr_dwt_dbid_s1_q[entry] <= li_mshr_rxrsp_dbid_s0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_dwt_dbid_s1_q[entry] <= '0;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_get_rd_receipt_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_get_rd_receipt_s1_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_get_rd_receipt_s1_q[entry] <= 1'b0;
                else if(mshr_rsp_entry_vec_s0[entry] && mshr_get_rd_receipt_s0)
                    mshr_get_rd_receipt_s1_q[entry] <= 1'b1;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_pcrdtype_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_pcrdtype_s1_q[entry] <= '0;
                else if(mshr_rsp_entry_vec_s0[entry] && mshr_get_retry_s0)
                    mshr_pcrdtype_s1_q[entry] <= mshr_pcrd_type_get_s0;
                else
                    ;
            end
        end
    endgenerate

    generate
        for(entry=0;entry<`MSHR_PCRDTYPE_NUMS;entry=entry+1)begin : mshr_pcrdtype_cnt_s1_comb_logic
            assign mshr_pcrdtype_cnt_upd_s1[entry] = (mshr_pcrdgrant_frist_s0 & (mshr_pcrd_type_get_s0 == entry)) ||
                   ((mshr_retry_alloc_s0 & (mshr_pcrdtype_cnt_s1_q[entry] != {`MSHR_ENTRIES_WIDTH{1'b0}}) & mshr_pcrd_type_get_s0 == entry));
            // Sec 2.11 (p.2-145): more than one P-Credit of a type can be outstanding,
            // so this is a count, not a flag.
            assign mshr_pcrdtype_cnt_s1[entry]     = (mshr_pcrdgrant_frist_s0 & (mshr_pcrd_type_get_s0 == entry)) ?
                   (mshr_pcrdtype_cnt_s1_q[entry] + {{(`MSHR_ENTRIES_WIDTH-1){1'b0}},1'b1}) :
                   (mshr_pcrdtype_cnt_s1_q[entry] - {{(`MSHR_ENTRIES_WIDTH-1){1'b0}},1'b1});
        end
    endgenerate

    generate
        for(entry=0;entry<`MSHR_PCRDTYPE_NUMS;entry=entry+1)
            always_ff @(posedge clk or posedge rst)begin : mshr_pcrdtype_cnt_s1_q_timing_logic
                if(rst == 1'b1)
                    mshr_pcrdtype_cnt_s1_q[entry] <= {`MSHR_ENTRIES_WIDTH{1'b0}};
                else if(mshr_pcrdtype_cnt_upd_s1[entry])
                    mshr_pcrdtype_cnt_s1_q[entry] <= mshr_pcrdtype_cnt_s1[entry];
                else
                    ;
            end
    endgenerate


    //************************************************************************//

    //                        mshr cpl decode logic

    //************************************************************************//

    assign mshr_l3_val_sx7  = l3_pipeval_sx7_q & !l3_replay_sx7_q;
    assign mshr_l3_dmt_sx7  = mshr_l3_val_sx7 & !l3_hit_sx7_q & !l3_sfhit_sx7_q & (mshr_excl_s1_q[l3_mshr_entry_sx7_q] == 1'b0) &
            opennoc_hnf_pkg::hnf_dmt_permitted(mshr_order_s1_q[l3_mshr_entry_sx7_q], mshr_compack_s1_q[l3_mshr_entry_sx7_q]) & (l3_opcode_sx7_q == chie_pkg::REQ_READUNIQUE | l3_opcode_sx7_q == chie_pkg::REQ_READCLEAN | l3_opcode_sx7_q == chie_pkg::REQ_READNOTSHAREDDIRTY) &
            // SS7.3 (p.7-298) permits DMT to the Stash target for a Data Pull, but the
            // downstream read this pass issues carries the Requester's ReturnNID and
            // ReturnTxnID -- so electing it would have the Subordinate answer the Stash
            // request itself, with data a StashOnce* never asked for. The Home takes the
            // line and sources the pull's CompData instead.
            ~mshr_stash_pull_issued_sx_q[l3_mshr_entry_sx7_q];

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_l3dat_sn_sx8_q_timing_logic
                if(rst == 1'b1)
                    mshr_l3dat_sn_sx8_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_l3dat_sn_sx8_q[entry] <= 1'b0;
                else if(mshr_l3dat_sn_sx7[entry])
                    mshr_l3dat_sn_sx8_q[entry] <= 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_l3_entry_vec_sx8_q_timing_logic
                if(rst == 1'b1)
                    mshr_l3_entry_vec_sx8_q[entry] <= 1'b0;
                else if(mshr_l3_entry_vec_sx7[entry])
                    mshr_l3_entry_vec_sx8_q[entry] <= 1'b1;
                else
                    mshr_l3_entry_vec_sx8_q[entry] <= 1'b0;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_l3hit_sx8_q_timing_logic
                if(rst == 1'b1)
                    mshr_l3hit_sx8_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_l3hit_sx8_q[entry] <= 1'b0;
                else if(mshr_l3_entry_vec_sx7[entry] && l3_rd_busy_s2_q[entry])
                    mshr_l3hit_sx8_q[entry] <= l3_hit_sx7_q;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_l3hit_d_sx8_q_timing_logic
                if(rst == 1'b1)
                    mshr_l3hit_d_sx8_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_l3hit_d_sx8_q[entry] <= 1'b0;
                else if(mshr_l3_entry_vec_sx7[entry] && l3_rd_busy_s2_q[entry])
                    mshr_l3hit_d_sx8_q[entry] <= l3_hit_d_sx7_q;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_snpdirect_sx8_q_timing_logic
                if(rst == 1'b1)
                    mshr_snpdirect_sx8_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_snpdirect_sx8_q[entry] <= 1'b0;
                else if(mshr_l3_entry_vec_sx7[entry] && l3_rd_busy_s2_q[entry])
                    mshr_snpdirect_sx8_q[entry] <= l3_snpdirect_sx7_q;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_retosrc_sx8_q_timing_logic
                if(rst == 1'b1)
                    mshr_retosrc_sx8_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_retosrc_sx8_q[entry] <= 1'b0;
                else if(mshr_l3_entry_vec_sx7[entry] && l3_rd_busy_s2_q[entry])
                    mshr_retosrc_sx8_q[entry] <= mshr_retosrc_entry_vec_sx8[entry];
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_wuf_neednosnp_vec_sx8_q_timing_logic
                if(rst == 1'b1)
                    mshr_wuf_neednosnp_vec_sx8_q[entry] <= 1'b0;
                else if(mshr_l3_entry_vec_sx7[entry] && !l3_sfhit_sx7_q && l3_rd_busy_s2_q[entry])
                    mshr_wuf_neednosnp_vec_sx8_q[entry] <= 1'b1;
                else
                    mshr_wuf_neednosnp_vec_sx8_q[entry] <= 1'b0;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_neednosnp_sx8_q_timing_logic
                if(rst == 1'b1)
                    mshr_neednosnp_sx8_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_neednosnp_sx8_q[entry] <= 1'b0;
                else if(mshr_l3_entry_vec_sx7[entry] && !l3_snpdirect_sx7_q && !l3_snpbrd_sx7_q)
                    mshr_neednosnp_sx8_q[entry] <= 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_snpcnt_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_snpcnt_sx_q[entry] <= {`MSHR_SNPCNT_WIDTH{1'b0}};
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_snpcnt_sx_q[entry] <= {`MSHR_SNPCNT_WIDTH{1'b0}};
                else if(mshr_l3_entry_vec_sx7[entry] && l3_rd_busy_s2_q[entry])
                    // Only a snoop round has responses to count; a read served by the L3 snoops no one.
                    mshr_snpcnt_sx_q[entry] <= mshr_needsnp_sx7[entry] ? l3_snp_cnt : {`MSHR_SNPCNT_WIDTH{1'b0}};
                else if(mshr_seq_s1_q[entry] && mshr_can_alloc_entry_s1_q[entry])
                    mshr_snpcnt_sx_q[entry] <= seq_snp_cnt;
                else if(mshr_snpq_s1_q[entry] && mshr_can_alloc_entry_s1_q[entry])
                    mshr_snpcnt_sx_q[entry] <= {{(`MSHR_SNPCNT_WIDTH-1){1'b0}}, |mshr_snpq_tgt_s1};
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_dmt_sx8_q_timing_logic
                if(rst == 1'b1)
                    mshr_dmt_sx8_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_dmt_sx8_q[entry] <= 1'b0;
                else if(mshr_can_alloc_entry_s1_q[entry])
                    mshr_dmt_sx8_q[entry] <= mshr_alloc_dmt_s1[entry];
                else if(mshr_l3_entry_vec_sx7[entry])
                    mshr_dmt_sx8_q[entry] <= (mshr_l3_dmt_sx7 | mshr_dmt_sx8_q[entry]);
                else if(mshr_snp_dmt_s1[entry])
                    mshr_dmt_sx8_q[entry] <= 1'b1;
                // The tags a Home-held line lacks are fetched for the Home, not the Requester.
                else if(mshr_tagfetch_go_sx[entry])
                    mshr_dmt_sx8_q[entry] <= 1'b0;
                // Sec 5.1.5 (p.5-251): "HN-F waits for the data response from memory,
                // merges the partial Snoop response data with the data response from
                // memory, and sends the resultant data to the Requester" -- so a read
                // that owes a merge is never a DMT, whatever its opcode.
                // mshr_snp_memrd_s1 is the post-snoop memory read and
                // mshr_snp_getid_s1_q the snoop data waiting to be merged into it.
                // The ReadOnce-only test alongside cannot see that case: PassDirty is
                // zero on SnpRespDataPtl_UD (Resp 0b010), and l3_fill_busy never arms
                // for a ReadOnce.
                else if((mshr_snp_memrd_s1[entry] && (|mshr_snp_getid_s1_q[entry])) ||
                        (mshr_ro_s1_q[entry] && (l3_fill_busy_sx_q[entry] || mshr_snp_d_s1_q[entry])))
                    mshr_dmt_sx8_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_dct_sx8_q_timing_logic
                if(rst == 1'b1)
                    mshr_dct_sx8_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_dct_sx8_q[entry] <= 1'b0;
                else if(mshr_l3_entry_vec_sx7[entry])
                    mshr_dct_sx8_q[entry] <= mshr_dct_set_sx8[entry];
                else
                    ;
            end
        end
    endgenerate

    always_comb begin: compute_snp_cnt_comb_logic
        l3_snp_cnt = 0;
        for (int i = 0; i < `RNF_NUM; i = i + 1) begin
            if (l3_snp_bit_sx7_q[i] == 1'b1) begin
                l3_snp_cnt = l3_snp_cnt + 1'b1;
            end
        end
    end

    // A snoop-filter back-invalidation names no holder, so it snoops every coherent
    // Requester. Table 15-1 (p.15-468, MUST) takes the ones that are not out of it:
    // an interface in Coherency Disconnect or Disabled must be sent no NEW snoop,
    // and its caches hold no coherent data for one to find.
    always_comb begin: compute_seq_snp_cnt_comb_logic
        seq_snp_cnt = 0;
        for (int i = 0; i < `RNF_NUM; i = i + 1) begin
            if (sysco_snp_gen_en[i] == 1'b1) begin
                seq_snp_cnt = seq_snp_cnt + 1'b1;
            end
        end
    end

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin
            always_ff @(posedge clk)begin : mshr_snp_bit_sx8_q_timing_logic
                if(mshr_can_retire_entry_sx1[entry])
                    mshr_snp_bit_sx8_q[entry] <= {`RNF_NUM{1'b0}};
                else if(mshr_l3_entry_vec_sx7[entry] && l3_rd_busy_s2_q[entry])
                    mshr_snp_bit_sx8_q[entry] <= l3_snp_bit_sx7_q;
                else if(mshr_seq_s1_q[entry] && mshr_can_alloc_entry_s1_q[entry])
                    mshr_snp_bit_sx8_q[entry] <= sysco_snp_gen_en;
                else if(mshr_snpq_s1_q[entry] && mshr_can_alloc_entry_s1_q[entry])
                    mshr_snp_bit_sx8_q[entry] <= mshr_snpq_tgt_s1;
                else
                    ;
            end

            // SS4.3 (p.4-191, MUST): "A stash snoop is permitted to be sent to one
            // RN-F only", so this stays the one-hot the pipeline widened the fan-out
            // with -- the fan-out itself may hold several snoopees, and the rest take
            // SS4.4.1's (p.4-194, MUST) invalidating snoop instead.
            always_ff @(posedge clk)begin : mshr_stash_bit_sx8_q_timing_logic
                if(mshr_can_retire_entry_sx1[entry])
                    mshr_stash_bit_sx8_q[entry] <= {`RNF_NUM{1'b0}};
                else if(mshr_l3_entry_vec_sx7[entry] && l3_rd_busy_s2_q[entry])
                    mshr_stash_bit_sx8_q[entry] <= l3_stash_bit_sx7_q;
                else if((mshr_seq_s1_q[entry] || mshr_snpq_s1_q[entry]) && mshr_can_alloc_entry_s1_q[entry])
                    mshr_stash_bit_sx8_q[entry] <= {`RNF_NUM{1'b0}};
                else
                    ;
            end

            always_ff @(posedge clk)begin : mshr_snpcode_sx8_q_timing_logic
                if(mshr_can_retire_entry_sx1[entry])
                    mshr_snpcode_sx8_q[entry] <= chie_pkg::SNP_SNPLCRDRETURN;
                else if(mshr_l3_entry_vec_sx7[entry])
                    mshr_snpcode_sx8_q[entry] <= mshr_snpcode_sx7;
                else if(mshr_seq_s1_q[entry])
                    mshr_snpcode_sx8_q[entry] <= chie_pkg::SNP_SNPCLEANINVALID;
                else if(mshr_snpq_s1_q[entry])
                    mshr_snpcode_sx8_q[entry] <= chie_pkg::SNP_SNPQUERY;
                else
                    ;
            end
        end
    endgenerate

    // SS4.3 (p.4-192, MUST): "The Snoop response must include the precise state of
    // the cache line at the targeted Snoopee", which is what the port reports; an
    // interface outside the coherency domain is sent none (Table 15-1 p.15-468).
    always_ff @(posedge clk or posedge rst)begin : mshr_snpq_rsp_timing_logic
        if(rst == 1'b1) begin
            mshr_snpq_sent_q    <= 1'b0;
            mshr_snpq_resp_q    <= chie_pkg::RESP_I;
            mshr_snpq_resperr_q <= chie_pkg::RESP_ERR_NORM_OK;
        end
        else if(|(mshr_snpq_s1_q & mshr_can_alloc_entry_s1_q)) begin
            mshr_snpq_sent_q    <= |mshr_snpq_tgt_s1;
            mshr_snpq_resp_q    <= chie_pkg::RESP_I;
            mshr_snpq_resperr_q <= chie_pkg::RESP_ERR_NORM_OK;
        end
        else if(|(mshr_snprsp_entry_vec_s0 & mshr_snpq_s1_q)) begin
            mshr_snpq_resp_q    <= li_mshr_rxrsp_resp_s0;
            mshr_snpq_resperr_q <= li_mshr_rxrsp_resperr_s0;
        end
        else
            ;
    end
    assign snpq_rsp_valid   = |(mshr_can_retire_entry_sx1 & mshr_snpq_s1_q);
    assign snpq_rsp_sent    = mshr_snpq_sent_q;
    assign snpq_rsp_resp    = mshr_snpq_resp_q;
    assign snpq_rsp_resperr = mshr_snpq_resperr_q;

    always_comb begin : l3_opcode_decode_comb_logic
        case(l3_opcode_sx7_q)
            chie_pkg::REQ_READONCE           :
                mshr_snpcode_sx7 = chie_pkg::SNP_SNPONCE;
            // Table 4-24 (Sec 4.4.2 p.4-194) gives ReadUnique the snoop SnpUnique, and
            // Sec 4.4.2 (p.4-196) permits replacing an Invalidating snoop only by
            // SnpUnique or SnpCleanInvalid. SnpMakeInvalid is not reachable from a
            // read: Sec 2.3.9 (p.2-84) allows it only SnpResp, so a Snoopee holding
            // the line Dirty would discard it and the L3 copy would be served stale.
            chie_pkg::REQ_READUNIQUE         :
                mshr_snpcode_sx7 = chie_pkg::SNP_SNPUNIQUE;
            // Table 4-24 (Sec 4.4.2 p.4-194) gives ReadOnceCleanInvalid/MakeInvalid
            // SnpUnique or SnpOnceFwd; Sec 4.4.2 (p.4-196) withholds SnpMakeInvalid.
            chie_pkg::REQ_READONCECLEANINVALID,
            chie_pkg::REQ_READONCEMAKEINVALID :
                mshr_snpcode_sx7 = chie_pkg::SNP_SNPUNIQUE;
            // Sec 4.4.2 (p.4-196) permits "SnpNotSharedDirty or SnpShared or SnpClean
            // for ReadNotSharedDirty, ReadShared, and ReadClean" -- Table 4-42
            // (Sec 4.8.1 p.4-223) gives the three one row set at the Snoopee, so a
            // ReadShared takes SnpShared, and under DCT SnpSharedFwd. Table 4-53
            // (Sec 4.8.3 p.4-234) lets that forward SD_PD, passing dirtiness to the
            // Requester: the directory already records it a holder, which a later
            // request snoops for its data. A ReadPreferUnique this Home serves Shared
            // takes SnpPreferUnique, Table 4-24's (p.4-194) own row for it.
            chie_pkg::REQ_READNOTSHAREDDIRTY :
                mshr_snpcode_sx7 = mshr_prefunq_s1_q[l3_mshr_entry_sx7_q]  ? chie_pkg::SNP_SNPPREFERUNIQUE :
                                   mshr_rdshared_s1_q[l3_mshr_entry_sx7_q] ? chie_pkg::SNP_SNPSHARED
                                                                           : chie_pkg::SNP_SNPNOTSHAREDDIRTY;
            chie_pkg::REQ_READCLEAN          :
                mshr_snpcode_sx7 = chie_pkg::SNP_SNPCLEAN;
            chie_pkg::REQ_WRITEUNIQUEPTL     :
                mshr_snpcode_sx7 = chie_pkg::SNP_SNPUNIQUE;
            // SS4.4.2 (p.4-196, MUST): SnpMakeInvalid only for TagOp Update; SnpCleanInvalid
            // otherwise, which returns the Dirty tags.
            chie_pkg::REQ_WRITEUNIQUEFULL    :
                mshr_snpcode_sx7 = mshr_tagop_update[l3_mshr_entry_sx7_q] ? chie_pkg::SNP_SNPMAKEINVALID
                                                                          : chie_pkg::SNP_SNPCLEANINVALID;
            chie_pkg::REQ_CLEANSHARED        :
                mshr_snpcode_sx7 = chie_pkg::SNP_SNPCLEANSHARED;
            chie_pkg::REQ_CLEANUNIQUE        :
                mshr_snpcode_sx7 = chie_pkg::SNP_SNPCLEANINVALID;
            chie_pkg::REQ_CLEANINVALID       :
                mshr_snpcode_sx7 = chie_pkg::SNP_SNPCLEANINVALID;
            chie_pkg::REQ_MAKEUNIQUE         :
                mshr_snpcode_sx7 = mshr_tagop_update[l3_mshr_entry_sx7_q] ? chie_pkg::SNP_SNPMAKEINVALID
                                                                          : chie_pkg::SNP_SNPCLEANINVALID;
            default mshr_snpcode_sx7 = chie_pkg::SNP_SNPLCRDRETURN;
        endcase
    end

    generate
        for(entry=0;
                entry<`MSHR_ENTRIES_NUM;
                entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_l3_resp_sx8_q_timing_logic
                if(rst == 1'b1)begin
                    mshr_l3_resp_sx8_q[entry] <= chie_pkg::RESP_I;
                end
                else if(mshr_can_retire_entry_sx1[entry])begin
                    mshr_l3_resp_sx8_q[entry] <= chie_pkg::RESP_I;
                end
                else if(mshr_l3_entry_vec_sx7[entry])begin
                    case(l3_opcode_sx7_q)
                        chie_pkg::REQ_READUNIQUE          :
                            mshr_l3_resp_sx8_q[entry] <= l3_hit_d_sx7_q? chie_pkg::RESP_UC_PD:chie_pkg::RESP_UC_UD;
                        chie_pkg::REQ_READCLEAN           :
                            mshr_l3_resp_sx8_q[entry] <= ((!l3_sfhit_sx7_q & !(l3_hit_d_sx7_q & l3_hit_sx7_q))||((l3_hit_d_sx7_q & l3_hit_sx7_q) & !l3_sfhit_sx7_q))? chie_pkg::RESP_UC_UD:chie_pkg::RESP_SC;
                        chie_pkg::REQ_READNOTSHAREDDIRTY  :
                            mshr_l3_resp_sx8_q[entry] <= (!l3_sfhit_sx7_q & l3_hit_d_sx7_q)? chie_pkg::RESP_UC_PD: (!l3_sfhit_sx7_q & !l3_hit_d_sx7_q)? chie_pkg::RESP_UC_UD:chie_pkg::RESP_SC;
                        default:
                            mshr_l3_resp_sx8_q[entry] <= chie_pkg::RESP_I;
                    endcase
                end
                else
                    ;
            end
        end
    endgenerate

    generate
        for(entry=0;
                entry<`MSHR_ENTRIES_NUM;
                entry=entry+1) begin : mshr_l3_decode_comb_logic
            assign mshr_l3_replay_sx7[entry]
                   = (l3_mshr_entry_sx7_q == entry) & l3_pipeval_sx7_q & l3_replay_sx7_q;
            assign mshr_l3_entry_vec_sx7[entry] = mshr_l3_val_sx7 & (l3_mshr_entry_sx7_q == entry);
            assign mshr_clr_l3busy_sx7[entry]   = mshr_l3_entry_vec_sx7[entry];
            assign mshr_l3_rd_l3fill_sx7[entry] = mshr_l3_entry_vec_sx7[entry] & ((!l3_hit_sx7_q & l3_sfhit_sx7_q & (mshr_rdnosd_s1_q[entry] | mshr_rc_s1_q[entry])));
            assign mshr_old_dat_fill_go_s1[entry] = mshr_old_dat_l3fill_s1[entry] & ~mshr_compack_busy_sx_q[entry] & ~mshr_rn_data_busy_sx_q[entry];
            // Table 4-33 (SS4.7.1 p.4-212): a ReadClean leaves a Unique Requester Unique and
            // has one in UD or SD drop memory's data, so that data is not cached for a
            // Requester the directory cannot place outside the line (SS1.5.1 p.1-26).
            assign mshr_rd_fill_drop_s1[entry]  = mshr_rd_fill_snp_only_q[entry] & ~(|mshr_snp_getid_s1_q[entry]);
            assign mshr_neednosnp_sx7[entry]    = mshr_l3_entry_vec_sx7[entry] & l3_rd_busy_s2_q[entry] & ((!l3_snpdirect_sx7_q & ~l3_snpbrd_sx7_q) | (l3_hit_sx7_q & (l3_opcode_sx7_q == chie_pkg::REQ_READONCE | l3_opcode_sx7_q == chie_pkg::REQ_READCLEAN | l3_opcode_sx7_q == chie_pkg::REQ_READNOTSHAREDDIRTY)));
            assign mshr_needsnp_sx7[entry]      = mshr_l3_entry_vec_sx7[entry] & (l3_snpdirect_sx7_q | l3_snpbrd_sx7_q) & ~(l3_hit_sx7_q & (l3_opcode_sx7_q == chie_pkg::REQ_READONCE | l3_opcode_sx7_q == chie_pkg::REQ_READCLEAN | l3_opcode_sx7_q == chie_pkg::REQ_READNOTSHAREDDIRTY));
            assign mshr_l3_memrd_sx7[entry]     = mshr_l3_entry_vec_sx7[entry] & ((l3_memrd_sx7_q & (l3_opcode_sx7_q != chie_pkg::REQ_WRITEUNIQUEPTL)) | (l3_memrd_sx7_q & (l3_opcode_sx7_q == chie_pkg::REQ_WRITEUNIQUEPTL) & mshr_l3_alloc_s1_q[entry] & (~l3_hit_sx7_q) & (~l3_sfhit_sx7_q)));
            assign mshr_l3_evict_sx7[entry]     = mshr_l3_entry_vec_sx7[entry] & l3_evict_sx7_q;
            assign mshr_l3_memwr_sx7[entry]     = mshr_l3_entry_vec_sx7[entry] & ((l3_hit_d_sx7_q & (l3_opcode_sx7_q == chie_pkg::REQ_CLEANSHARED | l3_opcode_sx7_q == chie_pkg::REQ_CLEANINVALID | l3_opcode_sx7_q == chie_pkg::REQ_CLEANUNIQUE | (!l3_sfhit_sx7_q & l3_opcode_sx7_q == chie_pkg::REQ_READCLEAN))) |
                    ((l3_opcode_sx7_q == chie_pkg::REQ_WRITEUNIQUEPTL) & ~mshr_l3_alloc_s1_q[entry] & ~l3_sfhit_sx7_q & l3_rd_busy_s2_q[entry]) |
                    ((l3_opcode_sx7_q == chie_pkg::REQ_WRITEUNIQUEFULL) & mshr_wuf_seq[entry] & ~l3_sfhit_sx7_q & l3_rd_busy_s2_q[entry]) |
                    mshr_l3_tagwb_sx7[entry]) & ~(mshr_needsnp_sx7[entry] & mshr_l3wb_round_s1[entry]);
            assign mshr_l3dat_rn_sx7[entry]     = mshr_l3_entry_vec_sx7[entry] & l3_hit_sx7_q & (l3_opcode_sx7_q == chie_pkg::REQ_READONCE | l3_opcode_sx7_q == chie_pkg::REQ_READONCECLEANINVALID | l3_opcode_sx7_q == chie_pkg::REQ_READONCEMAKEINVALID | l3_opcode_sx7_q == chie_pkg::REQ_READCLEAN | l3_opcode_sx7_q == chie_pkg::REQ_READNOTSHAREDDIRTY | l3_opcode_sx7_q == chie_pkg::REQ_READUNIQUE);
            // SS12.1 (p.12-372, MUST): a cache holding data without its tags reads both.
            assign mshr_l3_tagfetch_sx7[entry]  = (mshr_l3dat_rn_sx7[entry] |
                                                   (mshr_l3_entry_vec_sx7[entry] & l3_hit_sx7_q & (l3_opcode_sx7_q == chie_pkg::REQ_WRITEUNIQUEPTL))) &
                                                  mshr_needs_tags[entry] & l3_rd_busy_s2_q[entry] & ~l3_tags_full_sx7_q;
            // SS12.3 (p.12-374, MUST): Dirty tags leaving the L3 are written back unless passed Dirty.
            assign mshr_l3_tagwb_sx7[entry]     = mshr_l3_entry_vec_sx7[entry] & l3_hit_sx7_q & l3_hit_d_sx7_q & l3_tags_dirty_sx7_q & l3_rd_busy_s2_q[entry] &
                   ((((l3_opcode_sx7_q == chie_pkg::REQ_READUNIQUE) |
                      ((l3_opcode_sx7_q == chie_pkg::REQ_READNOTSHAREDDIRTY) & ~l3_sfhit_sx7_q)) & ~mshr_rd_owes_tags[entry]) |
                    ((l3_opcode_sx7_q == chie_pkg::REQ_MAKEUNIQUE) & ~mshr_tagop_update[entry]));
            assign mshr_l3dat_sn_sx7[entry]     = (mshr_l3_entry_vec_sx7[entry] & l3_hit_d_sx7_q & (l3_opcode_sx7_q == chie_pkg::REQ_CLEANUNIQUE | l3_opcode_sx7_q == chie_pkg::REQ_CLEANSHARED | l3_opcode_sx7_q == chie_pkg::REQ_CLEANINVALID | (l3_opcode_sx7_q == chie_pkg::REQ_READCLEAN & !l3_sfhit_sx7_q))) | (l3_evict_sx7_q & mshr_l3_entry_vec_sx7[entry]) |
                   mshr_l3_tagwb_sx7[entry];
        end
    endgenerate

    //************************************************************************//

    //                        mshr set/clr busy/rdy logic

    //************************************************************************//

    generate
        for(entry=0;
                entry<`MSHR_ENTRIES_NUM;
                entry=entry+1) begin : mshr_busy_rdy_deocde_comb_logic
            // The Data Pull's pass is a cache read the entry makes on its own account,
            // so it claims the same busy bit an allocated read does -- every SX7 result
            // register and the neednosnp gate gather nothing without it.
            assign l3_rd_busy_set_s1[entry]
                   = (mshr_alloc_l3rd_s1[entry] & ~excl_fail_s1) | mshr_stash_pull_go_sx[entry];
            assign l3_rd_busy_clr_s1[entry]          = (mshr_clr_l3busy_sx7[entry]);
            assign l3_fill_busy_set_sx[entry]        = (mshr_alloc_l3fill_s1[entry]) ||
                   (mshr_l3_rd_l3fill_sx7[entry]);
            assign l3_fill_busy_clr_sx[entry]        = (mshr_clr_l3busy_sx7[entry] & (~l3_rd_busy_s2_q[entry])) ||
                   (mshr_dat_stop_cb_s1_q[entry] & mshr_dat_entry_vec_s1_q[entry]) ||
                   (l3_fill_data_busy_sx_q[entry] & mshr_old_dat_fill_go_s1[entry] & mshr_rd_fill_drop_s1[entry]);
            assign l3_rd_rdy_set_s2[entry]           = (mshr_alloc_l3rd_s1[entry] & (~excl_fail_s1)) ||
                   (mshr_stash_pull_go_sx[entry]) ||
                   (mshr_l3_replay_sx7[entry] & l3_rd_busy_s2_q[entry]);
            // SS2.5.2 (p.2-87) bounds TxnID reuse by what is outstanding, and one MSHR
            // entry is one downstream TxnID -- so the pass that fetches the line for
            // the Data Pull waits until the Stash request's own downstream transaction
            // has completed, rather than racing it under the same identifier.
            // SS4.11.2 (p.4-243): while a Snoop response is pending only RetryAck/ReadReceipt may go to the
            // line, and the Data Pull is completed as a ReadUnique (Table 7-2): it waits for the whole round.
            // The last Snoop response may itself arm the write's memory access, so the registered snoop busy
            // bit is waited for too: it falls as that access's own busy bit rises.
            assign mshr_stash_pull_issued_sx[entry]  = mshr_stash_pull_issued_sx_q[entry];
            // SS2.8.5 (p.2-122, MUST): an ordered write is not visible to other observers until its CompAck,
            // and the Stash target is one, so the pull also waits for the CompAck the write owes.
            assign mshr_stash_pull_go_sx[entry]      = mshr_stash_pull_s1_q[entry] & ~mshr_snp_pending_sx[entry] &
                   ~mshr_snp_busy_sx_q[entry] & ~mshr_tagfetch_pend_sx_q[entry] & ~mshr_compack_busy_sx_q[entry] &
                   ~mshr_stash_pull_issued_sx_q[entry] &
                   ~mshr_mem_rd_busy_sx_q[entry] & ~mshr_mem_wr_busy_sx_q[entry] &
                   ~mshr_sn_data_busy_sx_q[entry] &
                   ~mshr_pipeline_busy_sx[entry] & ~l3_rd_rdy_s2_q[entry] & ~l3_fill_rdy_s2_q[entry];
            // Each pass clears the ready flag of its own kind, as presented at SX1.
            assign l3_rd_rdy_clr_s2[entry]           = (~l3_mshr_wr_op_sx7_q & mshr_l3_entry_vec_sx1[entry] & ~mshr_l3_fill_sx1_q);
            assign l3_fill_rdy_set_s2[entry]         = (l3_fill_data_busy_sx_q[entry] & (mshr_all_dat_alloc_s1[entry] | mshr_new_dat_l3fill_s1[entry]) & ~mshr_dat_stop_cb_s1_q[entry]) ||
                   (l3_fill_data_busy_sx_q[entry] & mshr_old_dat_fill_go_s1[entry] & ~mshr_rd_fill_drop_s1[entry]) ||
                   (mshr_l3_replay_sx7[entry] & ~l3_rd_busy_s2_q[entry]);
            assign l3_fill_rdy_clr_s2[entry]         = (~l3_mshr_wr_op_sx7_q & mshr_l3_entry_vec_sx1[entry] & mshr_l3_fill_sx1_q);
            assign l3_fill_data_busy_set_sx[entry]   = (mshr_alloc_l3fill_s1[entry]) ||
                   (mshr_l3_rd_l3fill_sx7[entry]);
            assign l3_fill_data_busy_clr_sx[entry]   = (mshr_all_dat_alloc_s1[entry]) ||
                   (mshr_new_dat_l3fill_s1[entry]) ||
                   (mshr_old_dat_fill_go_s1[entry]);
            assign mshr_snp_busy_set_sx[entry]       = (mshr_alloc_snp_s1[entry] & ~excl_fail_s1);
            assign mshr_snp_busy_clr_sx[entry]       = (mshr_neednosnp_sx7[entry]) ||
                   (mshr_snp_getall_s1[entry]);
            // One MSHR entry is one downstream TxnID (SS2.5.2 p.2-87), so the tag fetch waits.
            assign mshr_tagfetch_go_sx[entry]        = mshr_tagfetch_pend_sx_q[entry] & ~dbf_mshr_tags_full_sx[entry] &
                   (mshr_neednosnp_sx8_q[entry] | mshr_snp_getall_s1[entry]) &
                   ~l3_rd_busy_s2_q[entry] & ~mshr_mem_rd_busy_sx_q[entry] & ~mshr_mem_wr_busy_sx_q[entry] &
                   ~mshr_mem_rd_rdy_sx_q[entry] & ~mshr_mem_wr_rdy_sx_q[entry] &
                   ~mshr_sn_data_busy_sx_q[entry] & ~(mshr_rn_data_busy_sx_q[entry] & ~mshr_atomicrd_s1_q[entry]) &
                   ~mshr_txdat_rn_rdy_sx_q[entry] &
                   ~mshr_snprsp_entry_vec_s1_q[entry] & ~mshr_snpdat_entry_vec_s1_q[entry] & ~mshr_l3_entry_vec_sx7[entry];
            assign mshr_mem_rd_busy_set_sx[entry]    = (mshr_alloc_memrd_s1[entry]) || (mshr_l3_memrd_sx7[entry]) || (mshr_snp_memrd_s1[entry]) ||
                   (mshr_tagfetch_go_sx[entry]);
            assign mshr_mem_rd_busy_clr_sx[entry]    = (mshr_dat_to_rn_s1[entry]) ||
                   (mshr_get_compack_s1_q[entry] & mshr_dmt_sx8_q[entry] & ~mshr_sep_rd_sx[entry]) ||
                   (mshr_get_rd_receipt_s1_q[entry]) ||
                   (mshr_all_dat_alloc_s1[entry]) ||
                   (mshr_tagfetch_issued_sx_q[entry] & mshr_dat_old_get_s1_q[entry] & mshr_dat_entry_vec_s1_q[entry]);
            // A merged WriteUniquePtl whose snoops returned data without the tags its Match
            // is performed against.
            assign mshr_snp_tagfetch_s1[entry]       = mshr_wup_s1_q[entry] & ~mshr_l3_alloc_s1_q[entry] & ~mshr_atomic_s1_q[entry] &
                   mshr_needs_tags[entry] & mshr_snp_getall_s1[entry] & (mshr_snpdat_entry_vec_s1_q[entry] | mshr_snprsp_entry_vec_s1_q[entry]) &
                   (|mshr_snp_getid_s1_q[entry]) & ~dbf_mshr_tags_full_sx[entry];
            assign mshr_mem_wr_busy_set_sx[entry]    = (mshr_alloc_memwr_s1[entry] & ~excl_fail_s1) ||
                   (mshr_cb_wr_mem_s1_q[entry] & mshr_dat_entry_vec_s1_q[entry]) ||
                   (mshr_l3_memwr_sx7[entry]) ||
                   (mshr_snp_memwr_s1[entry] & (mshr_snpdat_entry_vec_s1_q[entry] | mshr_snprsp_entry_vec_s1_q[entry])) ||
                   (mshr_wup_memwr_s1[entry]) || (mshr_wuf_memwr_s1[entry]) ||
                   (mshr_l3_evict_sx7[entry]);
            // Sec 4.5.1 (p.4-199) lets a Subordinate combine Comp with the DBID grant,
            // so a Comp can arrive before the Home has sent a byte. Sec 2.5.2 (p.2-87,
            // MUST) keeps the TxnID taken until the write is really done.
            assign mshr_mem_wr_busy_clr_sx[entry]    = ((mshr_get_comp_s1_q[entry] | mshr_atm_fwd_rd_done_sx_q[entry]) & (~mshr_sn_data_busy_sx_q[entry]));
            assign mshr_mem_rd_rdy_set_sx[entry]     = (mshr_alloc_memrd_s1[entry] && txreq_mshr_bypass_lost_s1) ||
                   (mshr_l3_memrd_sx7[entry]) ||
                   (mshr_snp_memrd_s1[entry]) ||
                   (mshr_tagfetch_go_sx[entry]) ||
                   (mshr_mem_rd_busy_sx_q[entry] & mshr_resent_s1_q[entry]);
            assign mshr_mem_rd_rdy_clr_sx[entry]     = (txreq_mshr_won_sx1 & mshr_txreq_entry_vec_sx1[entry] & ~mshr_txreq_is_cmo_sx1 & mshr_txreq_is_rd_sx1);
            assign mshr_mem_wr_rdy_set_sx[entry]     = (mshr_alloc_memwr_s1[entry] & txreq_mshr_bypass_lost_s1 & ~excl_fail_s1) ||
                   (mshr_cb_wr_mem_s1_q[entry] & mshr_dat_entry_vec_s1_q[entry]) ||
                   (mshr_l3_memwr_sx7[entry]) ||
                   (mshr_snp_memwr_s1[entry] & (mshr_snpdat_entry_vec_s1_q[entry] | mshr_snprsp_entry_vec_s1_q[entry])) ||
                   (mshr_wup_memwr_s1[entry]) || (mshr_wuf_memwr_s1[entry]) ||
                   (mshr_l3_evict_sx7[entry]) ||
                   (mshr_mem_wr_busy_sx_q[entry] & mshr_resent_s1_q[entry]);
            assign mshr_mem_wr_rdy_clr_sx[entry]     = (txreq_mshr_won_sx1 & mshr_txreq_entry_vec_sx1[entry] & ~mshr_txreq_is_cmo_sx1 & ~mshr_txreq_is_rd_sx1);
            // Sec 16.1 (p.16-471, MUST) makes the Home's own persist response wait on
            // "the Comp response from the Subordinate", which is what the busy bit
            // holds -- so it is raised when the request goes out, not at allocation.
            // Sec 5.2.3 (p.5-258) puts the request itself after "the writing back of
            // all snooped Dirty data, if any, to the SN-F".
            assign mshr_cw_merge_sent_sx[entry]      = txreq_mshr_won_sx1 & mshr_txreq_entry_vec_sx1[entry] & mshr_txreq_cw_sx1;
            assign mshr_mem_cmo_busy_set_sx[entry]   = (mshr_mem_cmo_rdy_clr_sx[entry] & mshr_mem_cmo_rdy_sx_q[entry]) |
                                                       mshr_cw_merge_sent_sx[entry];
            assign mshr_mem_cmo_busy_clr_sx[entry]   = mshr_cmo_leg_comp_s1[entry] |
                                                       (mshr_compcmo_entry_vec_s1_q[entry] & mshr_cw_merge_s1_q[entry]);
            // SS2.11 (p.2-145, MUST): a retried request is sent again on its P-Credit, the
            // CMO leg like the read and write ones below.
            assign mshr_mem_cmo_rdy_set_sx[entry]    = (mshr_cw_owed_sx_q[entry] & mshr_dn_cmo_s1_q[entry] & ~mshr_cw_merge_s1_q[entry] &
                   ~mshr_mem_cmo_sent_sx_q[entry] &
                   ~mshr_mem_cmo_rdy_sx_q[entry] &
                   mshr_entry_valid_sx_q[entry] & ~sleep_sx_q[entry] &
                   ~(mshr_pipeline_busy_sx[entry] | mshr_mem_rd_busy_sx_q[entry] | mshr_mem_wr_busy_sx_q[entry] |
                     mshr_datbuf_busy_sx[entry] | mshr_rsp_busy_wr_sx[entry] | mshr_snp_busy_sx_q[entry] |
                     mshr_compack_busy_sx_q[entry] | mshr_txdat_rdy_sx[entry])) ||
                   (mshr_mem_cmo_busy_sx_q[entry] & mshr_resent_s1_q[entry] & ~mshr_cw_merge_s1_q[entry]);
            assign mshr_mem_cmo_rdy_clr_sx[entry]    = (txreq_mshr_won_sx1 & mshr_txreq_entry_vec_sx1[entry]);
            // Claimed at allocation, not at the send: Table 4-40 (SS4.7.4 p.4-219) gives
            // an AtomicLoad/Swap/Compare no Comp of its own, so the CompData is the only
            // thing it owes and mshr_entry_busy_sx -- which reads the registered busy
            // bits -- would otherwise judge the entry idle in the cycle the send is
            // armed and retire it under its own data response.
            assign mshr_rn_data_busy_set_sx[entry]   = (mshr_atomicrd_s1_q[entry] & mshr_can_alloc_entry_s1_q[entry]) ||
                   (mshr_atm_dat_owed_sx[entry]) ||
                   (mshr_dat_to_rn_s1[entry]) || (mshr_l3dat_rn_sx7[entry] & ~mshr_l3_tagfetch_sx7[entry]) ||
                   (mshr_errrd_s1_q[entry] & mshr_can_alloc_entry_s1_q[entry]);
            assign mshr_rn_data_busy_clr_sx[entry]   = (txdat_mshr_clr_dbf_busy_entry_vec_sx3[entry]);
            assign mshr_sn_data_busy_set_sx[entry]   = (mshr_alloc_datbuf_sn_s1[entry]) ||
                   (mshr_l3_memwr_sx7[entry]) ||
                   (mshr_snp_memwr_s1[entry] & (mshr_snpdat_entry_vec_s1_q[entry] | mshr_snprsp_entry_vec_s1_q[entry])) ||
                   (mshr_wup_memwr_s1[entry]) ||
                   (mshr_l3_evict_sx7[entry]) ||
                   (mshr_errwrdat_s1_q[entry] & mshr_can_alloc_entry_s1_q[entry]);
            assign mshr_sn_data_busy_clr_sx[entry]   = (mshr_excl_fail_s2_q[entry] & mshr_dat_new_get_s1_q[entry]) ||
                   (mshr_zero_dn_sent_sx_q[entry] & mshr_get_dbid_s1_q[entry]) ||
                   (~mshr_rn_data_busy_sx_q[entry] & txdat_mshr_clr_dbf_busy_entry_vec_sx3[entry]) ||
                   (mshr_dat_stop_cb_s1_q[entry] & mshr_dat_entry_vec_s1_q[entry]) ||
                   (mshr_errwrdat_s1_q[entry] & mshr_dat_new_get_s1_q[entry]);
            // Sec 4.11.2 (p.4-243, MUST): "While a Snoop transaction response is
            // pending, the only transaction responses that are permitted to be
            // sent to the same address are ... RetryAck and, if applicable, a
            // ReadReceipt for a Read request type." So the L3-hit release takes
            // the same (neednosnp | snp_getall) gate mshr_comp_rdy_set_s2 gives
            // a Dataless request. The deferred arm is a pulse, not a level: the
            // ready flop gives set priority over clear.
            // Sec 4.11.2 (p.4-243, MUST): while a Snoop response is pending, the only
            // responses permitted to that address are RetryAck, the grant and a
            // ReadReceipt -- so an Atomic's CompData takes the same (getall |
            // neednosnp) gate the WriteUnique Comp below does. One send per Atomic:
            // mshr_all_dat_alloc_s1 is a level settled by whichever arrival pulse
            // completed it, and more than one such pulse follows the merge.
            assign mshr_atm_dat_owed_sx[entry]       = mshr_atomicrd_s1_q[entry] & mshr_all_dat_alloc_s1[entry] &
                   (mshr_snp_getall_s1[entry] | mshr_neednosnp_sx8_q[entry]) &
                   ~mshr_atm_dat_sent_sx_q[entry] & ~mshr_txdat_rn_rdy_sx_q[entry];
            assign mshr_txdat_rn_rdy_set_sx[entry]   = (mshr_atm_dat_owed_sx[entry]) ||
                   (mshr_dat_to_rn_s1[entry]) ||
                   (mshr_l3dat_rn_sx7[entry] & mshr_neednosnp_sx7[entry] & ~mshr_l3_tagfetch_sx7[entry]) ||
                   (mshr_l3hit_sx8_q[entry] & (mshr_ru_s1_q[entry] | mshr_roinv_s1_q[entry]) & mshr_snp_getall_s1[entry] &
                    ~mshr_tagfetch_pend_sx_q[entry] &
                    (mshr_snprsp_entry_vec_s1_q[entry] | mshr_snpdat_entry_vec_s1_q[entry])) ||
                   (mshr_errrd_s1_q[entry] & mshr_dbf_home_fill_entry_sx1[entry]);
            assign mshr_txdat_rn_rdy_clr_sx[entry]   = (mshr_dbf_rd_to_rn_sx1_q & mshr_dbf_rd_entry_sx1[entry] & ~txdat_mshr_busy_sx);
            // What the entry owes the Subordinate, as a condition on its own state.
            // Each conjunct comes true at its own time -- the Requester's data, the
            // Subordinate's DBID, the snoop fan-out, the cache pass -- so qualifying
            // the arm with a same-cycle arrival pulse sends only when the last of them
            // happens to settle on a cycle one of those events lands. SS2.5.2 (p.2-87)
            // keeps the entry taken until the write completes, so a missed send
            // strands the entry rather than losing only the data.
            assign mshr_txdat_sn_owed_sx[entry]      = (mshr_wu_s1_q[entry] & ~mshr_l3_alloc_s1_q[entry] & mshr_dat_new_get_s1_q[entry] & mshr_get_dbid_s1_q[entry] & (mshr_snp_getall_s1[entry] | ((mshr_snpcnt_sx_q[entry]==0) & (l3_rd_busy_s2_q[entry] == 0)))) ||
                   ((mshr_wrnosnp_s1_q[entry]) & (mshr_dat_new_get_s1_q[entry] & mshr_get_dbid_s1_q[entry])) ||
                   ((mshr_wb_s1_q[entry] | mshr_wc_s1_q[entry]) & (mshr_dat_new_get_s1_q[entry] & mshr_rn_dat_get_d_s1_q[entry] & mshr_get_dbid_s1_q[entry])) ||
                   ((mshr_l3dat_sn_sx8_q[entry] | mshr_snp_memwr_s1[entry]) & mshr_get_dbid_s1_q[entry]);
            // One send per payload. mshr_sn_data_busy_sx_q is claimed when the payload
            // is acquired and released once the buffer read consumes it, so the level
            // on its own would re-arm inside that window.
            assign mshr_txdat_sn_sent_sx[entry]      = mshr_txdat_sn_sent_sx_q[entry] | mshr_txdat_sn_rdy_clr_sx[entry];
            assign mshr_txdat_sn_rdy_set_sx[entry]   = mshr_txdat_sn_owed_sx[entry] & mshr_sn_data_busy_sx_q[entry] &
                   ~mshr_txdat_sn_sent_sx[entry] & ~mshr_txdat_sn_rdy_sx_q[entry] & ~mshr_zero_dn_sent_sx_q[entry];
            assign mshr_txdat_sn_rdy_clr_sx[entry]   = (~mshr_dbf_rd_to_rn_sx1_q & mshr_dbf_rd_entry_sx1[entry] & ~txdat_mshr_busy_sx);
            // The err class is invisible to hnf_mshr_bypass, so txrsp_mshr_bypass_lost_s1
            // is never asserted for it; its arms hang off the allocation instead.
            assign mshr_dbid_rdy_set_s2[entry]       = (mshr_alloc_dbid_s1[entry] & txrsp_mshr_bypass_lost_s1 & ~mshr_alloc_dwt_s1[entry]) ||
                   (mshr_errwrdat_s1_q[entry] & mshr_can_alloc_entry_s1_q[entry]);
            assign mshr_dbid_rdy_clr_s2[entry]       = (mshr_txrsp_entry_vec_sx1[entry] & txrsp_mshr_won_sx1);
            // A read elected DMT after allocation owes its RespSepData when the ReadNoSnpSep
            // first goes out; a ReadNoSnp's was owed at allocation, as the bypass's.
            assign mshr_rd_receipt_rdy_set_s2[entry] = (mshr_alloc_rd_receipt_s1[entry] & txrsp_mshr_bypass_lost_s1) ||
                   (txreq_mshr_won_sx1 & mshr_txreq_entry_vec_sx1[entry] & mshr_txreq_is_rd_sx1 & mshr_sep_rd_sx[entry] &
                    ~mshr_rdnosnp_s1_q[entry] & ~mshr_retry_s1_q[entry]);
            assign mshr_rd_receipt_rdy_clr_s2[entry] = (mshr_txrsp_entry_vec_sx1[entry] & txrsp_mshr_won_sx1);
            // A Comp that lands once a separate CMO leg has gone is that leg's (it is sent only after
            // the write's Comp, Sec 4.2.4), not the write's: it must not arm the Requester's Comp again.
            assign mshr_cmo_leg_comp_s1[entry]       = mshr_comp_entry_vec_s1_q[entry] & mshr_mem_cmo_sent_sx_q[entry] & ~mshr_cw_merge_s1_q[entry];
            // SS7.2 (p.7-296): a DWT write's Comp needs its snoop round and the Subordinate's Comp, in either order. An issued Data Pull
            // implies a completed round (its go waits for it); its own pass must not arm the Comp a second time.
            assign mshr_comp_rdy_set_s2[entry]       = (mshr_wu_s1_q[entry] & ~mshr_atomicrd_s1_q[entry] & (mshr_snp_getall_s1[entry] | mshr_neednosnp_sx8_q[entry] | mshr_stash_pull_issued_sx_q[entry]) & mshr_get_comp_s1_q[entry] & mshr_dwt_s2_q[entry] & (mshr_snprsp_entry_vec_s1_q[entry] | mshr_snpdat_entry_vec_s1_q[entry] | (mshr_comp_entry_vec_s1_q[entry] & ~mshr_cmo_leg_comp_s1[entry]) | (mshr_wuf_neednosnp_vec_sx8_q[entry] & ~mshr_stash_pull_issued_sx_q[entry]))) ||
                   (mshr_wu_s1_q[entry] & ~mshr_atomicrd_s1_q[entry] & ~mshr_dwt_s2_q[entry] & (mshr_snp_getall_s1[entry] | mshr_neednosnp_sx7[entry]) & (mshr_snprsp_entry_vec_s1_q[entry] | mshr_snpdat_entry_vec_s1_q[entry] | (mshr_l3_entry_vec_sx7[entry] & ~mshr_stash_pull_issued_sx_q[entry] & ~l3_sfhit_sx7_q & l3_rd_busy_s2_q[entry]))) ||
                   ((mshr_wb_s1_q[entry] | mshr_wc_s1_q[entry] | mshr_we_s1_q[entry] | (mshr_wrnosnp_s1_q[entry] & ~mshr_wrzero_s1_q[entry] & ~mshr_atm_fwd_s1_q[entry])) & mshr_alloc_comp_s1[entry] & txrsp_mshr_bypass_lost_s1 & (~mshr_dwt_s2_q[entry])) ||
                   // A Write Zero owes its Comp on the Subordinate's, not at allocation:
                   // it sources its own line, so the arm above -- which releases the
                   // Comp with the grant -- would answer twice.
                   ((mshr_wrnosnp_s1_q[entry]) & (mshr_get_comp_s1_q[entry]) & mshr_comp_entry_vec_s1_q[entry] & ~mshr_cmo_leg_comp_s1[entry] & (mshr_dwt_s2_q[entry] | mshr_wrzero_s1_q[entry] | mshr_atm_fwd_s1_q[entry])) ||
                   ((mshr_cu_s1_q[entry] | mshr_cs_comp_s1[entry] | mshr_ci_comp_s1[entry] | mshr_mu_s1_q[entry] | mshr_evi_s1_q[entry]) & (mshr_neednosnp_sx7[entry] | mshr_snp_getall_s1[entry]) & (mshr_snprsp_entry_vec_s1_q[entry] | mshr_snpdat_entry_vec_s1_q[entry] | (mshr_l3_entry_vec_sx7[entry] & ~mshr_stash_pull_issued_sx_q[entry]))) ||
                   (mshr_cu_s1_q[entry] & excl_fail_s1 & mshr_can_alloc_entry_s1_q[entry]) ||
                   (mshr_err_s1_q[entry] & ~mshr_errrd_s1_q[entry] & ~mshr_errwrdat_s1_q[entry] & mshr_can_alloc_entry_s1_q[entry]) ||
                   (mshr_errwrdat_s1_q[entry] & mshr_dat_entry_vec_s1_q[entry] & mshr_dat_new_get_s1_q[entry]);
            assign mshr_comp_rdy_clr_s2[entry]       = (mshr_txrsp_entry_vec_sx1[entry] & txrsp_mshr_won_sx1);
            // A Write Zero's or a forwarded AtomicStore's grant comes from hnf_mshr_bypass
            // but its Comp does not (Sec 2.3.3 Figure 2-9: DBIDResp, then a Comp armed by
            // the Subordinate's), so -- like a DWT write -- the entry owes one the bypass
            // never sent, and must not retire before it goes.
            assign mshr_comp_busy_set_s2[entry]      = (mshr_alloc_comp_s1[entry] & txrsp_mshr_bypass_lost_s1) ||
                   (mshr_can_alloc_entry_s1_q[entry] & ~mshr_atomicrd_s1_q[entry] & (mshr_cu_s1_q[entry] | mshr_cs_comp_s1[entry] | mshr_ci_comp_s1[entry] | mshr_mu_s1_q[entry] | mshr_evi_s1_q[entry] | mshr_wu_s1_q[entry] | mshr_wrzero_s1_q[entry] | mshr_atm_fwd_s1_q[entry])) ||
                   (mshr_alloc_dwt_s1[entry]) ||
                   (mshr_err_s1_q[entry] & ~mshr_errrd_s1_q[entry] & mshr_can_alloc_entry_s1_q[entry]);
            assign mshr_comp_busy_clr_s2[entry]      = (mshr_txrsp_entry_vec_sx1[entry] & txrsp_mshr_won_sx1 & mshr_comp_rdy_s2_q[entry]);
            // Sec 2.8.3 (p.2-116, MUST) makes WriteEvictOrEvict's ExpCompAck a one
            // regardless -- "indicating the transaction will include a CompAck when
            // the Completer sends a Comp instead of a CompDBIDResp". This Home takes
            // Sec 2.3.2's (p.2-55) CompDBIDResp alternative, whose CopyBackWrData is
            // the implicit CompAck, so waiting on one would never retire the entry.
            // Table 2-8 (SS2.8.3 p.2-117) makes CompAck required for ReadUnique and
            // ReadNotSharedDirty at an RN-F, which is what a Data Pull is -- so the
            // entry owes one whatever the Stash request's own ExpCompAck said.
            // SS2.6 step 7 (p.2-110) sends it under this Home's DBID, the entry index.
            assign mshr_compack_busy_set_sx[entry]   = (mshr_can_alloc_entry_s0[entry] & li_mshr_rxreq_expcompack_s0
                                                        & (li_mshr_rxreq_opcode_s0 != chie_pkg::REQ_WRITEEVICTOREVICT)) ||
                   (mshr_txdat_rn_rdy_set_sx[entry] & mshr_stash_pull_s1_q[entry] & mshr_stash_pull_issued_sx_q[entry]);
            // With a Data Pull issued for a Stash write that expected CompAck, both CompAcks are owed.
            assign mshr_compack_busy_clr_sx[entry]   = mshr_get_compack_s1_q[entry] &
                   (~(mshr_stash_pull_issued_sx_q[entry] & mshr_compack_s1_q[entry]) | mshr_get_compack2_s1_q[entry]);
            assign mshr_txsnp_rdy_set_sx[entry]      = (mshr_needsnp_sx7[entry]) ||
                   ((mshr_seq_snp_s1[entry] | mshr_snpq_snp_s1[entry]) & mshr_can_alloc_entry_s1_q[entry]);
            assign mshr_txsnp_rdy_clr_sx[entry]      = (mshr_txsnp_entry_vec_sx1[entry] & ~txsnp_mshr_busy_sx1);
        end
    endgenerate

    generate
        for(entry=0;
                entry<`MSHR_ENTRIES_NUM;
                entry=entry+1) begin
            always_ff @(posedge clk or posedge rst)begin : mshr_excl_fail_s2_q_timing_logic
                if(rst == 1'b1)
                    mshr_excl_fail_s2_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_excl_fail_s2_q[entry] <= 1'b0;
                else if(mshr_can_alloc_entry_s1_q[entry])
                    mshr_excl_fail_s2_q[entry] <= excl_fail_s1;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_dwt_s2_q_timing_logic
                if(rst == 1'b1)
                    mshr_dwt_s2_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_dwt_s2_q[entry] <= 1'b0;
                else if(mshr_alloc_dwt_s1[entry])
                    mshr_dwt_s2_q[entry] <= 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_entry_valid_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_entry_valid_sx_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_entry_valid_sx_q[entry] <= 1'b0;
                else if(mshr_can_alloc_entry_s1_q[entry])
                    mshr_entry_valid_sx_q[entry] <= 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : l3_rd_busy_s2_q_timing_logic
                if(rst == 1'b1)
                    l3_rd_busy_s2_q[entry] <= 1'b0;
                else if(l3_rd_busy_set_s1[entry])
                    l3_rd_busy_s2_q[entry] <= 1'b1;
                else if(l3_rd_busy_clr_s1[entry])
                    l3_rd_busy_s2_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : l3_fill_busy_sx_q_timing_logic
                if(rst == 1'b1)
                    l3_fill_busy_sx_q[entry] <= 1'b0;
                else if(l3_fill_busy_set_sx[entry])
                    l3_fill_busy_sx_q[entry] <= 1'b1;
                else if(l3_fill_busy_clr_sx[entry])
                    l3_fill_busy_sx_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_rd_fill_snp_only_q_timing_logic
                if(rst == 1'b1)
                    mshr_rd_fill_snp_only_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_rd_fill_snp_only_q[entry] <= 1'b0;
                else if(mshr_l3_rd_l3fill_sx7[entry])
                    mshr_rd_fill_snp_only_q[entry] <= ~l3_rn_absent_sx7_q;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : l3_rd_rdy_s2_q_timing_logic
                if(rst == 1'b1)
                    l3_rd_rdy_s2_q[entry] <= 1'b0;
                else if(l3_rd_rdy_set_s2[entry])
                    l3_rd_rdy_s2_q[entry] <= 1'b1;
                else if(l3_rd_rdy_clr_s2[entry])
                    l3_rd_rdy_s2_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : l3_fill_rdy_s2_q_timing_logic
                if(rst == 1'b1)
                    l3_fill_rdy_s2_q[entry] <= 1'b0;
                else if(l3_fill_rdy_set_s2[entry])
                    l3_fill_rdy_s2_q[entry] <= 1'b1;
                else if(l3_fill_rdy_clr_s2[entry])
                    l3_fill_rdy_s2_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : l3_fill_data_busy_sx_q_timing_logic
                if(rst == 1'b1)
                    l3_fill_data_busy_sx_q[entry] <= 1'b0;
                else if(l3_fill_data_busy_set_sx[entry])
                    l3_fill_data_busy_sx_q[entry] <= 1'b1;
                else if(l3_fill_data_busy_clr_sx[entry])
                    l3_fill_data_busy_sx_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_snp_busy_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_snp_busy_sx_q[entry] <= 1'b0;
                else if(mshr_snp_busy_set_sx[entry])
                    mshr_snp_busy_sx_q[entry] <= 1'b1;
                else if(mshr_snp_busy_clr_sx[entry])
                    mshr_snp_busy_sx_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_mem_rd_busy_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_mem_rd_busy_sx_q[entry] <= 1'b0;
                else if(mshr_mem_rd_busy_set_sx[entry])
                    mshr_mem_rd_busy_sx_q[entry] <= 1'b1;
                else if(mshr_mem_rd_busy_clr_sx[entry])
                    mshr_mem_rd_busy_sx_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_mem_wr_busy_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_mem_wr_busy_sx_q[entry] <= 1'b0;
                else if(mshr_mem_wr_busy_set_sx[entry])
                    mshr_mem_wr_busy_sx_q[entry] <= 1'b1;
                else if(mshr_mem_wr_busy_clr_sx[entry])
                    mshr_mem_wr_busy_sx_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_mem_rd_rdy_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_mem_rd_rdy_sx_q[entry] <= 1'b0;
                else if(mshr_mem_rd_rdy_set_sx[entry])
                    mshr_mem_rd_rdy_sx_q[entry] <= 1'b1;
                else if(mshr_mem_rd_rdy_clr_sx[entry])
                    mshr_mem_rd_rdy_sx_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_mem_wr_rdy_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_mem_wr_rdy_sx_q[entry] <= 1'b0;
                else if(mshr_mem_wr_rdy_set_sx[entry])
                    mshr_mem_wr_rdy_sx_q[entry] <= 1'b1;
                else if(mshr_mem_wr_rdy_clr_sx[entry])
                    mshr_mem_wr_rdy_sx_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_mem_cmo_busy_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_mem_cmo_busy_sx_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_mem_cmo_busy_sx_q[entry] <= 1'b0;
                else if(mshr_mem_cmo_busy_set_sx[entry])
                    mshr_mem_cmo_busy_sx_q[entry] <= 1'b1;
                else if(mshr_mem_cmo_busy_clr_sx[entry])
                    mshr_mem_cmo_busy_sx_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_mem_cmo_rdy_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_mem_cmo_rdy_sx_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_mem_cmo_rdy_sx_q[entry] <= 1'b0;
                else if(mshr_mem_cmo_rdy_set_sx[entry])
                    mshr_mem_cmo_rdy_sx_q[entry] <= 1'b1;
                else if(mshr_mem_cmo_rdy_clr_sx[entry])
                    mshr_mem_cmo_rdy_sx_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_zero_dn_sent_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_zero_dn_sent_sx_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_zero_dn_sent_sx_q[entry] <= 1'b0;
                else if(txreq_mshr_won_sx1 & mshr_txreq_entry_vec_sx1[entry] & mshr_txreq_zero_sx1)
                    mshr_zero_dn_sent_sx_q[entry] <= 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_mem_cmo_sent_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_mem_cmo_sent_sx_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_mem_cmo_sent_sx_q[entry] <= 1'b0;
                else if((mshr_mem_cmo_rdy_clr_sx[entry] & mshr_mem_cmo_rdy_sx_q[entry]) | mshr_cw_merge_sent_sx[entry])
                    mshr_mem_cmo_sent_sx_q[entry] <= 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_rn_data_busy_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_rn_data_busy_sx_q[entry] <= 1'b0;
                else if(mshr_rn_data_busy_set_sx[entry])
                    mshr_rn_data_busy_sx_q[entry] <= 1'b1;
                else if(mshr_rn_data_busy_clr_sx[entry])
                    mshr_rn_data_busy_sx_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_sn_data_busy_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_sn_data_busy_sx_q[entry] <= 1'b0;
                else if(mshr_sn_data_busy_set_sx[entry])
                    mshr_sn_data_busy_sx_q[entry] <= 1'b1;
                else if(mshr_sn_data_busy_clr_sx[entry])
                    mshr_sn_data_busy_sx_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_txdat_rn_rdy_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_txdat_rn_rdy_sx_q[entry] <= 1'b0;
                else if(mshr_txdat_rn_rdy_set_sx[entry])
                    mshr_txdat_rn_rdy_sx_q[entry] <= 1'b1;
                else if(mshr_txdat_rn_rdy_clr_sx[entry])
                    mshr_txdat_rn_rdy_sx_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_txdat_sn_rdy_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_txdat_sn_rdy_sx_q[entry] <= 1'b0;
                else if(mshr_txdat_sn_rdy_set_sx[entry])
                    mshr_txdat_sn_rdy_sx_q[entry] <= 1'b1;
                else if(mshr_txdat_sn_rdy_clr_sx[entry])
                    mshr_txdat_sn_rdy_sx_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_tagfetch_pend_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_tagfetch_pend_sx_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry] | mshr_tagfetch_go_sx[entry] | dbf_mshr_tags_full_sx[entry])
                    mshr_tagfetch_pend_sx_q[entry] <= 1'b0;
                else if(mshr_l3_tagfetch_sx7[entry] | mshr_snp_tagfetch_s1[entry])
                    mshr_tagfetch_pend_sx_q[entry] <= 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_tagfetch_issued_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_tagfetch_issued_sx_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_tagfetch_issued_sx_q[entry] <= 1'b0;
                else if(mshr_tagfetch_go_sx[entry])
                    mshr_tagfetch_issued_sx_q[entry] <= 1'b1;
                else
                    ;
            end

            // SS12.13 (p.12-390, MUST): write data carries the TagOp its request was issued with.
            always_ff @(posedge clk or posedge rst)begin : mshr_dn_wr_tagop_q_timing_logic
                if(rst == 1'b1)
                    mshr_dn_wr_tagop_q[entry] <= chie_pkg::TAGOP_INVALID;
                else if(mshr_txreq_entry_vec_sx1[entry] & txreq_mshr_won_sx1 & ~mshr_txreq_is_rd_sx1 & ~mshr_txreq_is_cmo_sx1)
                    mshr_dn_wr_tagop_q[entry] <= mshr_txreq_tagop_sx1;
                else if(mshr_can_alloc_entry_s1_q[entry])
                    mshr_dn_wr_tagop_q[entry] <= opennoc_hnf_pkg::hnf_dn_wr_tagop(mshr_tagop_s1_q[entry], ~mshr_wrnosnpp_s1_q[entry],
                                                                                  mshr_memattr_s1_q[entry]);
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_dn_wr_full_q_timing_logic
                if(rst == 1'b1)
                    mshr_dn_wr_full_q[entry] <= 1'b0;
                else if(mshr_txreq_entry_vec_sx1[entry] & txreq_mshr_won_sx1 & ~mshr_txreq_is_rd_sx1 & ~mshr_txreq_is_cmo_sx1)
                    mshr_dn_wr_full_q[entry] <= ~mshr_txreq_wr_ptl_sx1;
                else if(mshr_can_alloc_entry_s1_q[entry])
                    mshr_dn_wr_full_q[entry] <= ~mshr_wrnosnpp_s1_q[entry];
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_stash_pull_issued_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_stash_pull_issued_sx_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_stash_pull_issued_sx_q[entry] <= 1'b0;
                else if(mshr_stash_pull_go_sx[entry])
                    mshr_stash_pull_issued_sx_q[entry] <= 1'b1;
                else
                    ;
            end

            // Marks the single cache pass that is the Data Pull's, from the cycle it
            // is armed to the cycle it enters the pipeline. The entry's own passes --
            // a fill writing the fetched line into the L3, above all -- must still
            // carry the Stash request's opcode, and the design asserts on a
            // ReadUnique presented with fill set.
            always_ff @(posedge clk or posedge rst)begin : mshr_stash_pull_busy_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_stash_pull_busy_sx_q[entry] <= 1'b0;
                else if(mshr_stash_pull_set_s0[entry])
                    mshr_stash_pull_busy_sx_q[entry] <= 1'b1;
                else if(mshr_txdat_rn_rdy_set_sx[entry] & mshr_stash_pull_s1_q[entry] &
                        mshr_stash_pull_issued_sx_q[entry])
                    mshr_stash_pull_busy_sx_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_stash_pull_pend_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_stash_pull_pend_sx_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_stash_pull_pend_sx_q[entry] <= 1'b0;
                // A replayed pass is presented again, and a replayed Data Pull is still the
                // stash target's read (SS7.1.1, Table 7-2), so it is marked again.
                else if(mshr_stash_pull_go_sx[entry] |
                        (mshr_l3_replay_sx7[entry] & l3_rd_busy_s2_q[entry] & mshr_stash_pull_issued_sx_q[entry]))
                    mshr_stash_pull_pend_sx_q[entry] <= 1'b1;
                else if(mshr_l3_entry_vec_sx1[entry])
                    mshr_stash_pull_pend_sx_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_atm_dat_sent_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_atm_dat_sent_sx_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry])
                    mshr_atm_dat_sent_sx_q[entry] <= 1'b0;
                else if(mshr_atm_dat_owed_sx[entry])
                    mshr_atm_dat_sent_sx_q[entry] <= 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_txdat_sn_sent_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_txdat_sn_sent_sx_q[entry] <= 1'b0;
                else if(mshr_can_retire_entry_sx1[entry] | mshr_sn_data_busy_set_sx[entry])
                    mshr_txdat_sn_sent_sx_q[entry] <= 1'b0;
                else if(mshr_txdat_sn_rdy_clr_sx[entry])
                    mshr_txdat_sn_sent_sx_q[entry] <= 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_dbid_rdy_s2_q_timing_logic
                if(rst == 1'b1)
                    mshr_dbid_rdy_s2_q[entry] <= 1'b0;
                else if(mshr_dbid_rdy_set_s2[entry])
                    mshr_dbid_rdy_s2_q[entry] <= 1'b1;
                else if(mshr_dbid_rdy_clr_s2[entry])
                    mshr_dbid_rdy_s2_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_rd_receipt_rdy_s2_q_timing_logic
                if(rst == 1'b1)
                    mshr_rd_receipt_rdy_s2_q[entry] <= 1'b0;
                else if(mshr_rd_receipt_rdy_set_s2[entry])
                    mshr_rd_receipt_rdy_s2_q[entry] <= 1'b1;
                else if(mshr_rd_receipt_rdy_clr_s2[entry])
                    mshr_rd_receipt_rdy_s2_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_comp_rdy_s2_q_timing_logic
                if(rst == 1'b1)
                    mshr_comp_rdy_s2_q[entry] <= 1'b0;
                else if (mshr_comp_rdy_set_s2[entry])
                    mshr_comp_rdy_s2_q[entry] <= 1'b1;
                else if(mshr_comp_rdy_clr_s2[entry])
                    mshr_comp_rdy_s2_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_comp_busy_s2_q_timing_logic
                if(rst == 1'b1)
                    mshr_comp_busy_s2_q[entry] <= 1'b0;
                else if(mshr_comp_busy_set_s2[entry])
                    mshr_comp_busy_s2_q[entry] <= 1'b1;
                else if(mshr_comp_busy_clr_s2[entry])
                    mshr_comp_busy_s2_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_compack_busy_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_compack_busy_sx_q[entry] <= 1'b0;
                else if(mshr_compack_busy_set_sx[entry])
                    mshr_compack_busy_sx_q[entry] <= 1'b1;
                else if(mshr_compack_busy_clr_sx[entry])
                    mshr_compack_busy_sx_q[entry] <= 1'b0;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_txsnp_rdy_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_txsnp_rdy_sx_q[entry] <= 1'b0;
                else if(mshr_txsnp_rdy_set_sx[entry])
                    mshr_txsnp_rdy_sx_q[entry] <= 1'b1;
                else if(mshr_txsnp_rdy_clr_sx[entry])
                    mshr_txsnp_rdy_sx_q[entry] <= 1'b0;
                else
                    ;
            end
        end
    endgenerate

    generate
        for (entry=0;
                entry<`MSHR_ENTRIES_NUM;
                entry=entry+1) begin : mshr_busy_rdy_set_comb_logic
            assign mshr_pipeline_busy_sx[entry]
                   = l3_rd_busy_s2_q[entry] | l3_fill_busy_sx_q[entry];
            assign mshr_mem_busy_sx[entry]      = mshr_mem_rd_busy_sx_q[entry] | mshr_mem_wr_busy_sx_q[entry] | mshr_mem_cmo_busy_sx_q[entry];
            // busy & ~rdy is "already on the wire": rdy clears when TXREQ wins, so only an
            // entry that has issued can hold another, and two entries cannot hold each other.
            assign mshr_dn_rd_sent_sx[entry]    = mshr_mem_rd_busy_sx_q[entry] & ~mshr_mem_rd_rdy_sx_q[entry];
            assign mshr_dn_wr_sent_sx[entry]    = mshr_mem_wr_busy_sx_q[entry] & ~mshr_mem_wr_rdy_sx_q[entry];
            assign mshr_dn_sent_sx[entry]       = mshr_dn_rd_sent_sx[entry] | mshr_dn_wr_sent_sx[entry] | mshr_mem_cmo_busy_sx_q[entry];
            // Sec 4.11 (p.4-242, MUST): the interconnect defines the order of transactions to
            // one cache line. Table 2-9 (p.2-119) Reserves Order 0b10/0b11 HN-F to SN-F and
            // Table 4-14 (p.4-179) pins every write there to 0b00, so an overlapping access
            // cannot express the order on the link and waits for the first to complete instead.
            assign mshr_dn_line_hold_sx[entry]  = |(mshr_dn_same_line_sx[entry] & mshr_dn_sent_sx & mshr_entry_valid_sx_q);
            assign mshr_datbuf_busy_sx[entry]   = mshr_rn_data_busy_sx_q[entry] | mshr_sn_data_busy_sx_q[entry];
            assign mshr_rsp_busy_wr_sx[entry]   = mshr_comp_busy_s2_q[entry] | mshr_dbid_rdy_s2_q[entry] | mshr_rd_receipt_rdy_s2_q[entry];
            assign mshr_rsp_busy_sx[entry]      = mshr_rsp_busy_wr_sx[entry] | mshr_cw_owed_sx_q[entry] | mshr_cw_rdy_sx_q[entry] |
                   mshr_tagmatch_owed_sx_q[entry] | mshr_tagmatch_rdy_sx_q[entry] | mshr_sd_comp_rdy_sx_q[entry] | mshr_ps_half_rdy_sx_q[entry];
            // Sec 4.2.4 (p.4-183): a receiver that separates the two legs must order
            // "the CMO request ... behind the write", and Sec 2.3.2 (p.2-58) lets the
            // Home wait for the write before returning CompCMO. Armed at the one
            // point that holds in every completion shape -- including the
            // CompDBIDResp hnf_mshr_bypass sent at allocation, which this module
            // never sees -- namely the entry having nothing else left outstanding.
            assign mshr_cw_rdy_set_sx[entry]    = mshr_cw_owed_sx_q[entry] & mshr_entry_valid_sx_q[entry] & ~sleep_sx_q[entry] &
                   (~mshr_dn_cmo_s1_q[entry] | mshr_mem_cmo_sent_sx_q[entry]) &
                   ~(mshr_pipeline_busy_sx[entry] | mshr_mem_busy_sx[entry] | mshr_datbuf_busy_sx[entry] |
                     mshr_rsp_busy_wr_sx[entry] | mshr_snp_busy_sx_q[entry] | mshr_compack_busy_sx_q[entry]);
            assign mshr_cw_sent_sx[entry]       = mshr_txrsp_entry_vec_sx1[entry] & txrsp_mshr_won_sx1 & mshr_cw_rdy_sx_q[entry];
            // Sec 12.11.1 (p.12-386, MUST): a TagOp Match write is owed a TagMatch
            // "even if the WriteData is canceled or a Tag Match is not performed", so
            // the debt is taken at allocation and outlives the entry's own completion.
            assign mshr_tagmatch_rdy_set_sx[entry] = mshr_tagmatch_owed_sx_q[entry] & mshr_entry_valid_sx_q[entry] & ~sleep_sx_q[entry] &
                   ~mshr_tagfetch_pend_sx_q[entry] &
                   ~(mshr_pipeline_busy_sx[entry] | mshr_mem_busy_sx[entry] | mshr_datbuf_busy_sx[entry] |
                     mshr_rsp_busy_wr_sx[entry] | mshr_snp_busy_sx_q[entry] | mshr_compack_busy_sx_q[entry]);
            // The CompCMO owns the slot where an entry owes both, so the two sent
            // terms name disjoint cycles and neither clears the other's debt.
            assign mshr_tagmatch_win_sx[entry]  = mshr_tagmatch_rdy_sx_q[entry] & ~mshr_cw_rdy_sx_q[entry] &
                   ~mshr_comp_rdy_s2_q[entry] & ~mshr_dbid_rdy_s2_q[entry] & ~mshr_rd_receipt_rdy_s2_q[entry] &
                   ~mshr_sd_comp_rdy_sx_q[entry] & ~mshr_ps_half_rdy_sx_q[entry];
            assign mshr_tagmatch_sent_sx[entry] = mshr_txrsp_entry_vec_sx1[entry] & txrsp_mshr_won_sx1 & mshr_tagmatch_win_sx[entry];
            assign mshr_txdat_rdy_sx[entry]     = mshr_txdat_rn_rdy_sx_q[entry] | mshr_txdat_sn_rdy_sx_q[entry];
            // SS2.5.2 (p.2-87, MUST): one entry is one downstream TxnID, so a read and a
            // write it owes at once -- a merge read and a Dirty write-back -- go one at a time.
            assign mshr_txreq_rdy_sx[entry]     = (mshr_mem_rd_rdy_sx_q[entry] & ~mshr_dn_wr_sent_sx[entry]) |
                                                  (mshr_mem_wr_rdy_sx_q[entry] & ~mshr_dn_rd_sent_sx[entry]) | mshr_mem_cmo_rdy_sx_q[entry];
            // A fill waits for the entry's lookup: a pass in flight behind a lookup that
            // replays reaches SX7 while read-busy is set and is taken for the lookup.
            // SS4.11.2 (p.4-243), SS5.6.4: a fill that evicts a Dirty line hands the entry's address over to that line, and a later
            // request to the entry's own line is no longer held back. The fill goes once the entry's snoops, its response, its read
            // data and its CompAck are done.
            assign mshr_pipeline_rdy_sx[entry]  = l3_rd_rdy_s2_q[entry] |
                                                  (l3_fill_rdy_s2_q[entry] & ~l3_rd_busy_s2_q[entry] & ~mshr_snp_busy_sx_q[entry] &
                                                   ~mshr_rsp_busy_wr_sx[entry] & ~mshr_rn_data_busy_sx_q[entry] & ~mshr_compack_busy_sx_q[entry]);
            assign mshr_txrsp_rdy_sx[entry]     = mshr_comp_rdy_s2_q[entry] | mshr_dbid_rdy_s2_q[entry] | mshr_rd_receipt_rdy_s2_q[entry] | mshr_cw_rdy_sx_q[entry] | mshr_tagmatch_rdy_sx_q[entry] |
                                                  mshr_sd_comp_rdy_sx_q[entry] | mshr_ps_half_rdy_sx_q[entry];
            assign mshr_txrsp_won_entry_sx[entry] = mshr_txrsp_entry_vec_sx1[entry] & txrsp_mshr_won_sx1;
            // SS7.3 (p.7-297): a StashOnceSep's Comp needs only the guarantee of no RetryAck,
            // which allocation gave, so it goes as the Stash snoop does and StashDone follows
            // the Snoop response. With no Stash snoop sent the two still go as CompStashDone.
            // A win clears every ready bit of the entry; the opcode select below then sends
            // the combined form where both halves are ready at once.
            always_ff @(posedge clk or posedge rst) begin : mshr_sd_comp_timing_logic
                if (rst == 1'b1) begin
                    mshr_sd_comp_rdy_sx_q[entry]  <= 1'b0;
                    mshr_sd_comp_sent_sx_q[entry] <= 1'b0;
                end
                else if (mshr_can_retire_entry_sx1[entry]) begin
                    mshr_sd_comp_rdy_sx_q[entry]  <= 1'b0;
                    mshr_sd_comp_sent_sx_q[entry] <= 1'b0;
                end
                else begin
                    if (mshr_txrsp_won_entry_sx[entry])
                        mshr_sd_comp_rdy_sx_q[entry]  <= 1'b0;
                    else if (mshr_stash_sep_s1_q[entry] & mshr_txsnp_rdy_clr_sx[entry] & mshr_txsnp_rdy_sx_q[entry] &
                             ~mshr_sd_comp_sent_sx_q[entry] & ~mshr_comp_rdy_s2_q[entry])
                        mshr_sd_comp_rdy_sx_q[entry]  <= 1'b1;
                    if (mshr_txrsp_won_entry_sx[entry] & mshr_sd_comp_rdy_sx_q[entry] & ~mshr_comp_rdy_s2_q[entry])
                        mshr_sd_comp_sent_sx_q[entry] <= 1'b1;
                end
            end
            // SS2.6.2 step 4 (p.2-102): the Comp or CompCMO of a persistent CMO goes once only the
            // downstream CleanSharedPersist is outstanding, and the Persist when that completes;
            // ready together, they go as CompPersist.
            assign mshr_ps_half_rdy_set_sx[entry] = mshr_cw_owed_sx_q[entry] & mshr_persist_rsp_s1_q[entry] & mshr_dn_cmo_s1_q[entry] &
                   ~mshr_cw_merge_s1_q[entry] & mshr_mem_cmo_sent_sx_q[entry] & mshr_mem_cmo_busy_sx_q[entry] &
                   ~mshr_ps_half_sent_sx_q[entry] & ~mshr_ps_half_rdy_sx_q[entry] & ~mshr_cw_rdy_sx_q[entry] &
                   mshr_entry_valid_sx_q[entry] & ~sleep_sx_q[entry] &
                   ~(mshr_pipeline_busy_sx[entry] | mshr_mem_rd_busy_sx_q[entry] | mshr_mem_wr_busy_sx_q[entry] | mshr_datbuf_busy_sx[entry] |
                     mshr_rsp_busy_wr_sx[entry] | mshr_snp_busy_sx_q[entry] | mshr_compack_busy_sx_q[entry]);
            always_ff @(posedge clk or posedge rst) begin : mshr_ps_half_timing_logic
                if (rst == 1'b1) begin
                    mshr_ps_half_rdy_sx_q[entry]  <= 1'b0;
                    mshr_ps_half_sent_sx_q[entry] <= 1'b0;
                end
                else if (mshr_can_retire_entry_sx1[entry]) begin
                    mshr_ps_half_rdy_sx_q[entry]  <= 1'b0;
                    mshr_ps_half_sent_sx_q[entry] <= 1'b0;
                end
                else begin
                    if (mshr_txrsp_won_entry_sx[entry])
                        mshr_ps_half_rdy_sx_q[entry]  <= 1'b0;
                    else if (mshr_ps_half_rdy_set_sx[entry])
                        mshr_ps_half_rdy_sx_q[entry]  <= 1'b1;
                    if (mshr_txrsp_won_entry_sx[entry] & mshr_ps_half_rdy_sx_q[entry] & ~mshr_cw_rdy_sx_q[entry])
                        mshr_ps_half_sent_sx_q[entry] <= 1'b1;
                end
            end
            // mshr_stash_pull_busy_sx_q is its own term rather than a claim on the data
            // buffer or the CompAck: SS7.3 (p.7-297) lets the Stash request's own Comp go
            // out before the Snoop response, so the entry would otherwise read as idle
            // between that Comp and the pull it still owes -- and borrowing those two
            // bits stalls the entry's own cache fill, which clears them. The set pulse
            // is folded in beside the flop because every other term here is registered:
            // the entry is idle by all of them in the cycle the Snoop response arrives,
            // and would retire out from under the pull before the flop caught it.
            assign mshr_entry_busy_sx[entry]    = mshr_pipeline_busy_sx[entry] | mshr_mem_busy_sx[entry] | mshr_datbuf_busy_sx[entry] | mshr_rsp_busy_sx[entry] | mshr_snp_busy_sx_q[entry] | mshr_compack_busy_sx_q[entry] | mshr_stash_pull_busy_sx_q[entry] | mshr_stash_pull_set_s0[entry] |
                                                  mshr_tagfetch_pend_sx_q[entry];

            // Raised from s1, so it lands the same cycle the write's own busy bits do
            // and cannot read the entry as idle in the window before they are set.
            always_ff @(posedge clk or posedge rst)begin : mshr_cw_owed_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_cw_owed_sx_q[entry] <= 1'b0;
                else if(mshr_cw_sent_sx[entry])
                    mshr_cw_owed_sx_q[entry] <= 1'b0;
                else if(mshr_can_alloc_entry_s1_q[entry])
                    mshr_cw_owed_sx_q[entry] <= mshr_cw_s1_q[entry] | mshr_cmo_defer_s1[entry];
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_cw_rdy_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_cw_rdy_sx_q[entry] <= 1'b0;
                else if(mshr_cw_sent_sx[entry])
                    mshr_cw_rdy_sx_q[entry] <= 1'b0;
                else if(mshr_cw_rdy_set_sx[entry])
                    mshr_cw_rdy_sx_q[entry] <= 1'b1;
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_tagmatch_owed_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_tagmatch_owed_sx_q[entry] <= 1'b0;
                else if(mshr_tagmatch_sent_sx[entry])
                    mshr_tagmatch_owed_sx_q[entry] <= 1'b0;
                // SS12.11.1 (p.12-386): the Subordinate answers a Match the Home forwards.
                else if(mshr_txreq_entry_vec_sx1[entry] & txreq_mshr_won_sx1 & mshr_txreq_wr_match_sx1)
                    mshr_tagmatch_owed_sx_q[entry] <= 1'b0;
                // SS12.11.3 (p.12-387, MUST): with no Match forwarded for memory that
                // is not Normal WriteBack, the Home owes the TagMatch itself.
                else if(mshr_can_alloc_entry_s1_q[entry])
                    mshr_tagmatch_owed_sx_q[entry] <= mshr_tagop_match_s1_q[entry] &
                        (mshr_wu_s1_q[entry] | ((mshr_wrnosnp_s1_q[entry] | mshr_wrnosnpp_s1_q[entry]) &
                                                (excl_fail_s1 | ~mshr_mte_mem[entry])));
                else
                    ;
            end

            always_ff @(posedge clk or posedge rst)begin : mshr_tagmatch_rdy_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_tagmatch_rdy_sx_q[entry] <= 1'b0;
                else if(mshr_tagmatch_sent_sx[entry])
                    mshr_tagmatch_rdy_sx_q[entry] <= 1'b0;
                else if(mshr_tagmatch_rdy_set_sx[entry])
                    mshr_tagmatch_rdy_sx_q[entry] <= 1'b1;
                else
                    ;
            end
        end
    endgenerate

    //************************************************************************//

    //                            mshr retire logic

    //************************************************************************//

    assign mshr_retire_rdy =  mshr_entry_valid_sx_q & ~mshr_entry_busy_sx & ~sleep_sx_q & {`MSHR_ENTRIES_NUM{~mshr_retire_busy_sx1_q}};

    assign mshr_retire_sx = |mshr_retire_rdy;

    always_ff @(posedge clk or posedge rst)begin : mshr_dbf_retired_valid_sx1_q_timing_logic
        if (rst == 1'b1)
            mshr_dbf_retired_valid_sx1_q <= 1'b0;
        else
            mshr_dbf_retired_valid_sx1_q <= mshr_retire_sx;
    end

    always_ff @(posedge clk or posedge rst)begin : mshr_retire_busy_sx1_q_timing_logic
        if (rst == 1'b1)
            mshr_retire_busy_sx1_q <= 1'b0;
        else
            mshr_retire_busy_sx1_q <= mshr_retire_sx;
    end

    always_comb begin:find_mshr_retire_min_idx_comb_logic
        mshr_retire_min_idx_sx             = {`MSHR_ENTRIES_WIDTH{1'b0}};
        found_retire_min_idx               = 1'b0;
        mshr_l3_seq_min_idx_retire_sx1     = 1'b0;
        for (int i = 0; i<`MSHR_ENTRIES_NUM; i=i+1) begin:find_mshr_retire_min_idx
            if(mshr_retire_rdy[i] == 1'b1 && !found_retire_min_idx)begin
                mshr_retire_min_idx_sx         = i[`MSHR_ENTRIES_WIDTH-1:0];
                mshr_l3_seq_min_idx_retire_sx1 = mshr_seq_s1_q[i];
                found_retire_min_idx           = 1'b1;
            end
            else begin
                mshr_retire_min_idx_sx         = mshr_retire_min_idx_sx;
                mshr_l3_seq_min_idx_retire_sx1 = mshr_l3_seq_min_idx_retire_sx1;
                found_retire_min_idx           = found_retire_min_idx;
            end
        end
    end

    assign mshr_dbf_retired_idx_sx = mshr_oldest_is_retire? mshr_retire_oldest_idx_sx : mshr_retire_min_idx_sx;

    always_ff @(posedge clk or posedge rst)begin : mshr_dbf_retired_idx_sx1_q_timing_logic
        if(rst == 1'b1)
            mshr_dbf_retired_idx_sx1_q <= {`MSHR_ENTRIES_WIDTH{1'b0}};
        else if(mshr_retire_sx == 1'b1)
            mshr_dbf_retired_idx_sx1_q <= mshr_dbf_retired_idx_sx;
        else
            mshr_dbf_retired_idx_sx1_q <= mshr_dbf_retired_idx_sx1_q;
    end

    generate
        for(entry=0;
                entry<`MSHR_ENTRIES_NUM;
                entry=entry+1) begin : mshr_retire_entry_comb_logic
            assign mshr_can_retire_entry_sx1[entry]
                   = mshr_dbf_retired_valid_sx1_q & (mshr_dbf_retired_idx_sx1_q == entry);
        end
    endgenerate

    //************************************************************************//

    //                            mshr seq retire logic

    //************************************************************************//

    always_comb begin:find_the_oldest_idx_entry
        mshr_retire_oldest_idx_sx             = {`MSHR_ENTRIES_WIDTH{1'b0}};
        mshr_oldest_is_retire                 = 1'b0;
        found_retire_oldest_idx               = 1'b0;
        mshr_l3_seq_oldest_idx_retire_sx1     = 1'b0;
        for (int i = 0; i<`MSHR_ENTRIES_NUM; i=i+1)begin : find_mshr_retire_oldest_idx
            if(mshrageq_v_sx2_q[0] & (mshrageq_mshr_idx_sx2_q[0] == i[`MSHR_ENTRIES_WIDTH-1:0]) & ~mshr_entry_busy_sx[i] & ~sleep_sx_q[i] & !found_retire_oldest_idx)begin
                mshr_retire_oldest_idx_sx         = i[`MSHR_ENTRIES_WIDTH-1:0];
                mshr_l3_seq_oldest_idx_retire_sx1 = mshr_seq_s1_q[i];
                mshr_oldest_is_retire             = 1'b1;
                found_retire_oldest_idx           = 1'b1;
            end
            else begin
                mshr_retire_oldest_idx_sx         = mshr_retire_oldest_idx_sx;
                mshr_l3_seq_oldest_idx_retire_sx1 = mshr_l3_seq_oldest_idx_retire_sx1;
                mshr_oldest_is_retire             = mshr_oldest_is_retire;
                found_retire_oldest_idx           = found_retire_oldest_idx;
            end
        end
    end

    assign mshr_l3_seq_retire_sx = mshr_oldest_is_retire? mshr_l3_seq_oldest_idx_retire_sx1 : mshr_l3_seq_min_idx_retire_sx1;

    always_ff @(posedge clk or posedge rst)begin : mshr_l3_seq_retire_sx1_q_timing_logic
        if(rst == 1'b1)
            mshr_l3_seq_retire_sx1_q <= 1'b0;
        else if(mshr_retire_sx == 1'b1)
            mshr_l3_seq_retire_sx1_q <= mshr_l3_seq_retire_sx;
        else
            mshr_l3_seq_retire_sx1_q <= 1'b0;
    end

    //************************************************************************//

    //                              mshrageq logic

    //************************************************************************//

    //mshrageq valid logic
    always_comb begin: find_next_ageq_alloc_entry_comb_logic
        mshrageq_alloc_entry_ptr_sx1                 = {`MSHR_ENTRIES_NUM{1'b0}};
        found_mshrageq_alloc_entry                   = 1'b0;
        if (mshrageq_v_sx2_q[`MSHR_ENTRIES_NUM-1] == 1'b1)
            mshrageq_alloc_entry_ptr_sx1               = {`MSHR_ENTRIES_NUM{1'b0}};
        else if (mshrageq_v_sx2_q[`MSHR_ENTRIES_NUM-1:0] == {`MSHR_ENTRIES_NUM{1'b0}})
            mshrageq_alloc_entry_ptr_sx1[0]            = 1'b1;
        else begin
            for (int entry = `MSHR_ENTRIES_NUM-1; entry>=1; entry=entry-1) begin : nxt_ageq_alloc_entry
                if ((mshrageq_v_sx2_q[entry] == 1'b0) && (mshrageq_v_sx2_q[entry-1] == 1'b1) && !found_mshrageq_alloc_entry) begin
                    mshrageq_alloc_entry_ptr_sx1[entry] = 1'b1;
                    found_mshrageq_alloc_entry          = 1'b1;
                end
                else begin
                    mshrageq_alloc_entry_ptr_sx1[entry] = mshrageq_alloc_entry_ptr_sx1[entry];
                    found_mshrageq_alloc_entry          = found_mshrageq_alloc_entry;
                end
            end
        end
    end

    //determine mshrageq allocate entry logic
    generate
        for(entry=0;
                entry<`MSHR_ENTRIES_NUM;
                entry=entry+1) begin
            assign mshrageq_alloc_entry_s1[entry]
                   = mshr_alloc_en_s1_q & mshrageq_alloc_entry_ptr_sx1[entry];
        end
    endgenerate

    //mshrageq shift logic
    //entry[0] no needs shift

    always_comb begin: mshrageq_shift_comb_logic
        mshrageq_shift = {`MSHR_ENTRIES_NUM{1'b0}};
        for (int i = 0; i<`MSHR_ENTRIES_NUM; i=i+1) begin
            if(i == 0)
                mshrageq_shift[i] = ~mshrageq_v_sx2_q[i];
            else
                mshrageq_shift[i] = mshrageq_shift[i-1] | ~mshrageq_v_sx2_q[i];
        end
    end

    //determine mshrageq retire entry logic
    generate
        for(entry=0;
                entry<`MSHR_ENTRIES_NUM;
                entry=entry+1) begin
            assign mshrageq_retire_entry_sx1[entry]
                   = mshrageq_v_sx2_q[entry] & mshr_dbf_retired_valid_sx1_q & (mshr_dbf_retired_idx_sx1_q == mshrageq_mshr_idx_sx2_q[entry]);
        end
    endgenerate

    always_ff @(posedge clk or posedge rst) begin: update_retire_valid_timing_logic
        if(rst == 1'b1)
            mshr_dbf_retired_valid_sx2_q <= 1'b0;
        else
            mshr_dbf_retired_valid_sx2_q <= mshr_dbf_retired_valid_sx1_q;
    end

    //mshr_ageq load new transaction
    assign mshrageq_shift_sx2   = {`MSHR_ENTRIES_NUM{mshr_dbf_retired_valid_sx2_q}} & mshrageq_shift;
    assign ageq_needs_shift_sx2 = |(mshrageq_v_sx2_q & mshrageq_shift_sx2);

    assign mshrageq_load_sx1 = (ageq_needs_shift_sx2 & mshr_dbf_retired_valid_sx2_q)? {1'b0, mshrageq_alloc_entry_s1[`MSHR_ENTRIES_NUM-1:1]}:
           mshrageq_alloc_entry_s1;

    assign mshrageq_flop_en_s1 = mshrageq_load_sx1         |
           mshrageq_retire_entry_sx1 |
           mshrageq_shift_sx2        ;

    assign mshrageq_v_sx1 = mshrageq_load_sx1 |
           (mshrageq_shift & {1'b0, mshrageq_v_sx2_q[`MSHR_ENTRIES_NUM-1:1] } & { 1'b0, ~mshrageq_retire_entry_sx1[`MSHR_ENTRIES_NUM-1:1] });  // shift and not done

    generate
        for(entry=0;
                entry<`MSHR_ENTRIES_NUM;
                entry=entry+1) begin
            always_ff @(posedge clk or posedge rst) begin: update_mshrageq_valid_timing_logic
                if (rst == 1'b1)
                    mshrageq_v_sx2_q[entry] <= 1'b0;
                else if (mshrageq_flop_en_s1[entry] == 1'b1)
                    mshrageq_v_sx2_q[entry] <= mshrageq_v_sx1[entry];
                else
                    mshrageq_v_sx2_q[entry] <= mshrageq_v_sx2_q[entry];
            end
        end
    endgenerate

    //mshr_ageq index logic
    always_comb begin: mshrageq_idx_comb_logic
        //last entry
        mshrageq_mshr_idx_sx1[`MSHR_ENTRIES_NUM-1] = mshrageq_load_sx1[`MSHR_ENTRIES_NUM-1]? mshr_entry_idx_alloc_s1_q: mshrageq_mshr_idx_sx2_q[`MSHR_ENTRIES_NUM-1];
        //rest entries
        for (int i = 0; i<`MSHR_ENTRIES_NUM-1; i=i+1) begin
            mshrageq_mshr_idx_sx1[i] = mshrageq_load_sx1[i]? mshr_entry_idx_alloc_s1_q: mshrageq_mshr_idx_sx2_q[i+1];
        end
    end

    generate
        for(entry=0;
                entry<`MSHR_ENTRIES_NUM;
                entry=entry+1) begin
            always_ff @(posedge clk) begin: update_mshrageq_idx_timing_logic
                if(rst == 1'b1)
                    mshrageq_mshr_idx_sx2_q[entry] <= {`MSHR_ENTRIES_WIDTH{1'b0}};
                else if (mshrageq_flop_en_s1[entry] == 1'b1)
                    mshrageq_mshr_idx_sx2_q[entry] <= mshrageq_mshr_idx_sx1[entry];
                else
                    mshrageq_mshr_idx_sx2_q[entry] <= mshrageq_mshr_idx_sx2_q[entry];
            end
        end
    endgenerate

    generate
        for(entry=0;
                entry<`MSHR_ENTRIES_NUM;
                entry=entry+1) begin : mshr_alloc_entry_comb_logic
            assign mshr_can_alloc_entry_s0[entry]
                   = mshr_alloc_en_s0 & (mshr_entry_idx_alloc_s0 == entry);
        end
    endgenerate

    always_ff @(posedge clk or posedge rst)begin : mshr_can_alloc_entry_s1_q_timing_logic
        if(rst == 1'b1)begin
            mshr_can_alloc_entry_s1_q <= {`MSHR_ENTRIES_NUM{1'b0}};
        end
        else begin
            mshr_can_alloc_entry_s1_q <= mshr_can_alloc_entry_s0;
        end
    end

    //************************************************************************//

    //                      mshr sleep/hazard/wakeup logic

    //************************************************************************//

    always_comb begin: rxreq_cam_hazard_entry_convert_to_idx
        found_rxreq_cam_hazard_idx     = 1'b0;
        rxreq_cam_hazard_idx_s1        = {`MSHR_ENTRIES_WIDTH{1'b0}};
        for (int i = 0;i<`MSHR_ENTRIES_NUM;i=i+1)begin
            if(rxreq_cam_hazard_entry_s1_q[i] == 1'b1 && !found_rxreq_cam_hazard_idx)begin
                rxreq_cam_hazard_idx_s1    = i[`MSHR_ENTRIES_WIDTH-1:0];
                found_rxreq_cam_hazard_idx = 1'b1;
            end
            else begin
                rxreq_cam_hazard_idx_s1    = rxreq_cam_hazard_idx_s1;
                found_rxreq_cam_hazard_idx = found_rxreq_cam_hazard_idx;
            end
        end
    end

    always_comb begin: pipe_sleep_entry_convert_to_idx
        found_pipe_sleep_idx     = 1'b0;
        pipe_sleep_idx_sx3       = {`MSHR_ENTRIES_WIDTH{1'b0}};
        for (int i = 0;i<`MSHR_ENTRIES_NUM;i=i+1)begin
            if(pipe_sleep_entry_sx3_q[i] == 1'b1 && !found_pipe_sleep_idx)begin
                pipe_sleep_idx_sx3   = i[`MSHR_ENTRIES_WIDTH-1:0];
                found_pipe_sleep_idx = 1'b1;
            end
            else begin
                pipe_sleep_idx_sx3   = pipe_sleep_idx_sx3;
                found_pipe_sleep_idx = found_pipe_sleep_idx;
            end
        end
    end

    always_comb begin: pipe_cam_hazard_entry_convert_to_idx
        found_pipe_cam_hazard_idx     = 1'b0;
        pipe_cam_hazard_idx_sx3       = {`MSHR_ENTRIES_WIDTH{1'b0}};
        for (int i = 0;i<`MSHR_ENTRIES_NUM;i=i+1)begin
            if(pipe_cam_hazard_entry_sx3_q[i] == 1'b1 && !found_pipe_cam_hazard_idx)begin
                pipe_cam_hazard_idx_sx3   = i[`MSHR_ENTRIES_WIDTH-1:0];
                found_pipe_cam_hazard_idx = 1'b1;
            end
            else begin
                pipe_cam_hazard_idx_sx3   = pipe_cam_hazard_idx_sx3;
                found_pipe_cam_hazard_idx = found_pipe_cam_hazard_idx;
            end
        end
    end

    wire rxreq_hz_sx = rxreq_cam_hazard_s1_q
         & ~((rxreq_cam_hazard_entry_s1_q == mshr_can_retire_entry_sx1) & mshr_dbf_retired_valid_sx1_q);
    wire pipe_hz_sx  = mshr_l3_hazard_valid_sx3_q
         & ~((pipe_cam_hazard_entry_sx3_q == mshr_can_retire_entry_sx1) & mshr_dbf_retired_valid_sx1_q);

    generate
        for(entry=0; entry<`MSHR_ENTRIES_NUM; entry=entry+1) begin : mshr_sleep_wakeup_gen
            wire wake_fire_sx = (mshr_dbf_retired_valid_sx1_q & (mshr_dbf_retired_idx_sx1_q == entry))
                              | (l3_evict_sx7_q               & (l3_mshr_entry_sx7_q        == entry));

            wire sleep_set_sx = (rxreq_hz_sx & (mshr_entry_idx_alloc_s1_q == entry))
                              | (pipe_hz_sx  & (pipe_sleep_idx_sx3        == entry));

            wire sleep_clr_sx = (mshr_dbf_retired_valid_sx1_q & need_to_wakeup_vec_sx_q[mshr_dbf_retired_idx_sx1_q][entry])
                              | (l3_evict_sx7_q               & need_to_wakeup_vec_sx_q[l3_mshr_entry_sx7_q       ][entry]);

            // Set beats clear: the coincidence means released from an old blocker
            // and slept for a fresh hazard in one cycle, and the fresh hazard's
            // own bit is recorded below in the same cycle.
            always_ff @(posedge clk or posedge rst) begin : mshr_sleep_timing_logic
                if(rst)               sleep_sx_q[entry] <= 1'b0;
                else if(sleep_set_sx) sleep_sx_q[entry] <= 1'b1;
                else if(sleep_clr_sx) sleep_sx_q[entry] <= 1'b0;
            end

            always_ff @(posedge clk or posedge rst) begin : need_to_wakeup_vec_timing_logic
                if(rst)
                    need_to_wakeup_vec_sx_q[entry] <= {`MSHR_ENTRIES_NUM{1'b0}};
                else
                    for (int s = 0; s<`MSHR_ENTRIES_NUM; s=s+1)
                        if((rxreq_hz_sx & (rxreq_cam_hazard_idx_s1 == entry) & (mshr_entry_idx_alloc_s1_q == s[`MSHR_ENTRIES_WIDTH-1:0]))
                         | (pipe_hz_sx  & (pipe_cam_hazard_idx_sx3 == entry) & (pipe_sleep_idx_sx3        == s[`MSHR_ENTRIES_WIDTH-1:0])))
                            need_to_wakeup_vec_sx_q[entry][s] <= 1'b1;
                        else if(wake_fire_sx)
                            need_to_wakeup_vec_sx_q[entry][s] <= 1'b0;
            end
        end
    endgenerate

    //************************************************************************//

    //                   Sec 2.8.3 CompAck window (p.2-116, MUST)

    //************************************************************************//

    // The address is mshr_addr_s1_q, not the address buffer's copy: that one is
    // rewritten to the victim's on an SLC eviction pass.
    assign mshr_dn_line_hold_s1 = mshr_dn_line_hold_sx[mshr_entry_idx_alloc_s1_q];

    always_comb begin : mshr_same_line_comb_logic
        for(int e = 0; e < `MSHR_ENTRIES_NUM; e = e+1)
            mshr_same_line_sx[e] = {`MSHR_ENTRIES_NUM{1'b0}};
        for(int e = 1; e < `MSHR_ENTRIES_NUM; e = e+1)
            for(int o = 0; o < e; o = o+1)
                if(mshr_addr_s1_q[o][chie_pkg::REQ_ADDR_WIDTH-1:`CACHE_BLOCK_OFFSET] ==
                   mshr_addr_s1_q[e][chie_pkg::REQ_ADDR_WIDTH-1:`CACHE_BLOCK_OFFSET])begin
                    mshr_same_line_sx[e][o] = 1'b1;
                    mshr_same_line_sx[o][e] = 1'b1;
                end
    end

    // An entry that took an SLC eviction also owes the Subordinate a write of the
    // victim line, which its requested line does not name.
    always_comb begin : mshr_dn_same_line_comb_logic
        for(int e = 0; e < `MSHR_ENTRIES_NUM; e = e+1)
            for(int o = 0; o < `MSHR_ENTRIES_NUM; o = o+1)
                mshr_dn_same_line_sx[e][o] = mshr_same_line_sx[e][o] | ((e != o) & (
                    (mshr_evict_pending_sx_q[o] &
                     (mshr_victim_line_sx_q[o] == mshr_addr_s1_q[e][chie_pkg::REQ_ADDR_WIDTH-1:`CACHE_BLOCK_OFFSET])) |
                    (mshr_evict_pending_sx_q[e] &
                     (mshr_victim_line_sx_q[e] == mshr_addr_s1_q[o][chie_pkg::REQ_ADDR_WIDTH-1:`CACHE_BLOCK_OFFSET])) |
                    (mshr_evict_pending_sx_q[e] & mshr_evict_pending_sx_q[o] &
                     (mshr_victim_line_sx_q[e] == mshr_victim_line_sx_q[o]))));
    end

    generate
        for(entry=0; entry<`MSHR_ENTRIES_NUM; entry=entry+1) begin : mshr_compack_owed_comb_logic
            // "An HN-F ... waits for CompAck before sending a subsequent snoop to
            // the same address" is stated over the CompAck alone, so
            // mshr_compack_busy_sx_q is the window and how the completion was
            // sourced does not narrow it. What does is the entry still owing snoops
            // of its own, which is mshr_snp_busy_sx_q -- and the entry being asleep:
            // Sec 4.11.2 (p.4-243) opens the wait "once a completion is sent", a
            // sleeper has sent none, and the entry it sleeps behind may be the one
            // held, which Sec 2.9.7 (p.2-133) forbids: "does not deadlock".
            assign mshr_compack_owed_rn_sx[entry] =
                   {`RNF_NUM{mshr_entry_valid_sx_q[entry] & mshr_compack_busy_sx_q[entry] &
                             ~sleep_sx_q[entry] &
                             ~mshr_txsnp_rdy_sx_q[entry] & ~mshr_snp_busy_sx_q[entry]}}
                   & mshr_srcid_onehot_s1_q[entry];

            // Held, not dropped -- mshr_txsnp_rdy_sx_q is a level. No cycle: the
            // blocking entry waits only on its CompAck, an RXRSP that Sec 13.4.1
            // (p.13-397, MUST) makes independent of every other channel.
            always_comb begin
                mshr_snp_compack_block_sx[entry] = {`RNF_NUM{1'b0}};
                for(int o = 0; o < `MSHR_ENTRIES_NUM; o = o+1)
                    if(mshr_same_line_sx[entry][o])
                        mshr_snp_compack_block_sx[entry] = mshr_snp_compack_block_sx[entry] |
                                                           mshr_compack_owed_rn_sx[o];
            end

            assign mshr_txsnp_compack_hold_sx[entry] =
                   |(mshr_snp_bit_sx8_q[entry] & mshr_snp_compack_block_sx[entry]);
        end
    endgenerate

    //************************************************************************//

    //                   mshr find 1 entry to send logic

    //************************************************************************//

    generate
        for(entry=0;
                entry<`MSHR_ENTRIES_NUM;
                entry=entry+1) begin : mshr_determine_entry_comb_logic
            assign txreq_wrap_ageq_vec[entry]
                   = mshrageq_v_sx2_q[0] & (mshrageq_mshr_idx_sx2_q[0]==entry) & mshr_txreq_rdy_sx[entry] & (~sleep_sx_q[entry]) & (~mshr_dn_line_hold_sx[entry]) & mshr_entry_valid_sx_q[entry] &
                   (txreq_mshr_won_sx1 | (~mshr_txreq_valid_sx1_q)) & (((~mshr_txreq_valid_sx1_q)) | (mshr_txreq_txnid_sx1_q!=entry));

            assign txreq_wrap_other_vec[entry] = mshr_txreq_rdy_sx[entry] & (~sleep_sx_q[entry]) & (~mshr_dn_line_hold_sx[entry]) & mshr_entry_valid_sx_q[entry] & (txreq_mshr_won_sx1 | (~mshr_txreq_valid_sx1_q)) &
                   (((~mshr_txreq_valid_sx1_q)) | (mshr_txreq_txnid_sx1_q!=entry));

            assign txrsp_wrap_ageq_vec[entry] = mshrageq_v_sx2_q[0] & (mshrageq_mshr_idx_sx2_q[0]==entry) & mshr_txrsp_rdy_sx[entry] & (~sleep_sx_q[entry]) & mshr_entry_valid_sx_q[entry] &
                   (txrsp_mshr_won_sx1 | (~mshr_txrsp_valid_sx1_q)) & (((~mshr_txrsp_valid_sx1_q)) | (mshr_txrsp_idx_sx1_q!=entry));

            assign txrsp_wrap_other_vec[entry] = mshr_txrsp_rdy_sx[entry] & (~sleep_sx_q[entry]) & mshr_entry_valid_sx_q[entry] & (txrsp_mshr_won_sx1 | (~mshr_txrsp_valid_sx1_q)) &
                   (((~mshr_txrsp_valid_sx1_q)) | (mshr_txrsp_idx_sx1_q!=entry));

            assign txsnp_wrap_ageq_vec[entry] = mshrageq_v_sx2_q[0] & (mshrageq_mshr_idx_sx2_q[0]==entry) & mshr_txsnp_rdy_sx_q[entry] & (~sleep_sx_q[entry]) & mshr_entry_valid_sx_q[entry] & (~txsnp_mshr_busy_sx1) &
                   ((~mshr_txsnp_valid_sx1_q) | (mshr_txsnp_txnid_sx1_q!=entry)) & (~mshr_txsnp_compack_hold_sx[entry]);

            assign txsnp_wrap_other_vec[entry] = mshr_txsnp_rdy_sx_q[entry] & (~sleep_sx_q[entry]) & mshr_entry_valid_sx_q[entry] & (~txsnp_mshr_busy_sx1) & ((~mshr_txsnp_valid_sx1_q) | (mshr_txsnp_txnid_sx1_q!=entry)) & (~mshr_txsnp_compack_hold_sx[entry]);

            assign txdat_wrap_ageq_vec[entry] = mshrageq_v_sx2_q[0] & (mshrageq_mshr_idx_sx2_q[0]==entry) & mshr_txdat_rdy_sx[entry] & (~sleep_sx_q[entry]) & mshr_entry_valid_sx_q[entry] & (~txdat_mshr_busy_sx) &
                   ((~mshr_dbf_rd_valid_sx1_q) | (mshr_dbf_rd_idx_sx1_q!=entry));

            assign txdat_wrap_other_vec[entry] = mshr_txdat_rdy_sx[entry] & (~sleep_sx_q[entry]) & mshr_entry_valid_sx_q[entry] & (~txdat_mshr_busy_sx) & ((!mshr_dbf_rd_valid_sx1_q) | (mshr_dbf_rd_idx_sx1_q!=entry));

            assign cpl_wrap_ageq_vec[entry] = mshrageq_v_sx2_q[0] & (mshrageq_mshr_idx_sx2_q[0]==entry) & mshr_pipeline_rdy_sx[entry] & (~sleep_sx_q[entry]) & (~(l3_mshr_wr_op_sx7_q & mshr_l3_req_en_sx1_q)) & mshr_entry_valid_sx_q[entry] &
                   ((~mshr_l3_req_en_sx1_q) | (mshr_l3_entry_idx_sx1_q!=entry));

            assign cpl_wrap_other_vec[entry] = mshr_pipeline_rdy_sx[entry] & (~sleep_sx_q[entry]) & (~(l3_mshr_wr_op_sx7_q & mshr_l3_req_en_sx1_q)) & mshr_entry_valid_sx_q[entry] & ((~mshr_l3_req_en_sx1_q) | (mshr_l3_entry_idx_sx1_q!=entry));
        end
    endgenerate

    //************************************************************************//

    //                      mshr txreqflit wrap logic

    //************************************************************************//

    always_comb begin: txreq_wrap_other_ptr_comb_logic
        txreq_wrap_other_ptr_vector = {`MSHR_ENTRIES_NUM{1'b0}};
        txreq_wrap_other_ptr        = {`MSHR_ENTRIES_NUM{1'b0}};
        found_txreq_wrap_other_ptr  = 1'b0;
        txreq_wrap_other_idx        = {`MSHR_ENTRIES_WIDTH{1'b0}};

        for (int i = 1; i<`MSHR_ENTRIES_NUM; i=i+1)begin
            txreq_wrap_other_ptr_vector[i] = txreq_wrap_other_ptr_vector[i-1] | txreq_wrap_other_vec[i-1];
        end

        for (int i = 0; i<`MSHR_ENTRIES_NUM; i=i+1)begin
            txreq_wrap_other_ptr[i] = ~txreq_wrap_other_ptr_vector[i] & txreq_wrap_other_vec[i];
            if(txreq_wrap_other_ptr[i] == 1'b1 & found_txreq_wrap_other_ptr == 1'b0)begin
                txreq_wrap_other_idx = i[`MSHR_ENTRIES_WIDTH-1:0];
                found_txreq_wrap_other_ptr = 1'b1;
            end
            else begin
                txreq_wrap_other_idx = txreq_wrap_other_idx;
                found_txreq_wrap_other_ptr = found_txreq_wrap_other_ptr;
            end
        end
    end

    always_ff @(posedge clk or posedge rst)begin : mshr_txreq_timing_logic
        if(rst == 1'b1)begin
            mshr_txreq_valid_sx1_q     <= 1'b0;
            mshr_txreq_txnid_sx1_q     <= '0;
        end
        else if(txreq_wrap_ageq_vec[mshrageq_mshr_idx_sx2_q[0]])begin
            mshr_txreq_valid_sx1_q     <= 1'b1;
            mshr_txreq_txnid_sx1_q     <= {{(12-`MSHR_ENTRIES_WIDTH){1'b0}}, mshrageq_mshr_idx_sx2_q[0]};
        end
        else if(txreq_wrap_other_ptr[txreq_wrap_other_idx])begin
            mshr_txreq_valid_sx1_q     <= 1'b1;
            mshr_txreq_txnid_sx1_q     <= {{(12-`MSHR_ENTRIES_WIDTH){1'b0}}, txreq_wrap_other_idx};
        end
        else if(txreq_mshr_won_sx1 && mshr_txreq_valid_sx1_q)begin
            mshr_txreq_valid_sx1_q     <= 1'b0;
            mshr_txreq_txnid_sx1_q     <= '0;
        end
    end

    generate
        for(entry=0;
                entry<`MSHR_ENTRIES_NUM;
                entry=entry+1) begin : mshr_txreq_entry_vec_sx1_comb_logic
            assign mshr_txreq_entry_vec_sx1[entry]
                   = (mshr_txreq_txnid_sx1_q == entry) & mshr_txreq_valid_sx1_q;
        end
    endgenerate

    assign mshr_txreq_qos_sx1         = (mshr_qos_s1_q[mshr_txreq_entry_idx_sx1]);
    // The flit this entry sends follows the READY bit that won arbitration:
    // mem_rd_busy clears on completion events that can land between TXREQ pending
    // and TXREQ winning.
    assign mshr_txreq_is_rd_sx1       = mshr_mem_rd_rdy_sx_q[mshr_txreq_entry_idx_sx1];
    assign mshr_txreq_is_cmo_sx1      = mshr_mem_cmo_rdy_sx_q[mshr_txreq_entry_idx_sx1];
    // Sec 13.10.24 (p.13-430): ReturnNID/ReturnTxnID belong to DMT on the read and
    // to DWT on the write, so each is read on the flit it applies to.
    // SS2.5.3 (p.2-88): a WriteNoSnp with TagOp Match names the Requester as ReturnNID.
    assign mshr_txreq_fwd_sx1         = mshr_txreq_is_rd_sx1 ? mshr_dmt_sx8_q[mshr_txreq_entry_idx_sx1]
                                                             : (mshr_dwt_s2_q[mshr_txreq_entry_idx_sx1] | mshr_txreq_wr_match_sx1);
    assign mshr_txreq_wr_match_sx1    = ~mshr_txreq_is_rd_sx1 & ~mshr_txreq_is_cmo_sx1 & (mshr_txreq_tagop_sx1 == chie_pkg::TAGOP_MATCH);
    // SS2.6.2 step 2 (p.2-102): a CleanSharedPersistSep passed on carries the original
    // request's PGroupID, and names its Requester as ReturnNID for the Persist.
    assign mshr_txreq_cmo_sep_sx1     = (mshr_txreq_is_cmo_sx1 &
                                         (mshr_dn_cmo_op_s1_q[mshr_txreq_entry_idx_sx1] == chie_pkg::REQ_CLEANSHAREDPERSISTSEP)) |
                                        (mshr_txreq_cw_sx1 &
                                         (mshr_dn_cmo_op_s1_q[mshr_txreq_entry_idx_sx1] == chie_pkg::REQ_CLEANSHAREDPERSIST));
    // SS12.10 (p.12-385, MUST): a Match's TagGroupID "must be returned in the TagMatch".
    assign mshr_txreq_taggroupid_sx1  = (mshr_txreq_wr_match_sx1 | mshr_txreq_cmo_sep_sx1) ? mshr_pgroupid_s1_q[mshr_txreq_entry_idx_sx1] : 8'd0;
    // Any other CMO leg carries no Persist of its own -- where one is owed, the Home
    // owes it (Sec 16.1 p.16-471) -- so its ReturnNID and ReturnTxnID are inapplicable.
    assign mshr_txreq_returnnid_sx1   = mshr_txreq_cmo_sep_sx1 ? mshr_srcid_s1_q[mshr_txreq_entry_idx_sx1]
                                      : mshr_txreq_is_cmo_sx1 ? '0
                                      : (mshr_txreq_fwd_sx1?mshr_srcid_s1_q[mshr_txreq_entry_idx_sx1]:HNF_NID_PARAM[chie_pkg::NID_WIDTH-1:0]);
    // Table A-5 (p.A-486): a WriteNoSnpZero takes no DWT, so its ReturnTxnID is 0 (inapplicable).
    assign mshr_txreq_returntxnid_sx1 = (mshr_txreq_is_cmo_sx1 | mshr_txreq_zero_sx1 | (mshr_txreq_cmo_sep_sx1 & ~mshr_txreq_fwd_sx1)) ? '0
                                      : (mshr_txreq_fwd_sx1?mshr_txnid_s1_q[mshr_txreq_entry_idx_sx1]:mshr_txreq_txnid_sx1_q);
    // Sec 2.10.3 (p.2-135, MUST): a WriteNoSnpFull must assert every byte enable, so
    // a write-back whose only source was a partial Snoop response is Ptl.
    // Figure 2-17 (p.2-79): a Write Zero the Home passes on is a WriteNoSnpZero, with no
    // write data; DWT is never used for one (SS4.2.3 p.4-176).
    assign mshr_txreq_zero_sx1        = ~mshr_txreq_is_rd_sx1 & ~mshr_txreq_is_cmo_sx1 & ~mshr_txreq_evict_wr_sx1 & ~mshr_txreq_icn_wr_sx1 &
                                        mshr_wrzero_s1_q[mshr_txreq_entry_idx_sx1] & ~mshr_l3_alloc_s1_q[mshr_txreq_entry_idx_sx1];
    // SS16.2.2 (p.16-475): a Combined Write passed on as one (Table 4-18 p.4-182).
    assign mshr_txreq_cw_sx1          = ~mshr_txreq_is_rd_sx1 & ~mshr_txreq_is_cmo_sx1 & ~mshr_txreq_evict_wr_sx1 & ~mshr_txreq_icn_wr_sx1 &
                                        mshr_cw_merge_s1_q[mshr_txreq_entry_idx_sx1];
    // SS16.3.2 (p.16-479): an Atomic passed on as itself (Table 4-22 p.4-188).
    assign mshr_txreq_atm_sx1         = ~mshr_txreq_is_rd_sx1 & ~mshr_txreq_is_cmo_sx1 & ~mshr_txreq_evict_wr_sx1 & ~mshr_txreq_icn_wr_sx1 &
                                        mshr_atm_fwd_s1_q[mshr_txreq_entry_idx_sx1];
    assign mshr_txreq_endian_sx1      = mshr_txreq_atm_sx1 & mshr_endian_s1_q[mshr_txreq_entry_idx_sx1];
    // A resend (AllowRetry clear) of a write already sent repeats its Full/Ptl choice (Sec 2.11).
    assign mshr_txreq_wr_ptl_sx1      = (mshr_retry_s1_q[mshr_txreq_entry_idx_sx1] & mshr_wr_sent_q[mshr_txreq_entry_idx_sx1]) ?
                                        mshr_wr_ptl_q[mshr_txreq_entry_idx_sx1] : mshr_wr_ptl_live_sx[mshr_txreq_entry_idx_sx1];
    assign mshr_txreq_opcode_sx1      = mshr_txreq_is_cmo_sx1?mshr_dn_cmo_op_s1_q[mshr_txreq_entry_idx_sx1]:mshr_txreq_zero_sx1?chie_pkg::REQ_WRITENOSNPZERO:
                                        mshr_txreq_atm_sx1?mshr_atomic_op_s1_q[mshr_txreq_entry_idx_sx1]:
                                        mshr_txreq_cw_sx1?opennoc_hnf_pkg::hnf_dn_combined_of(mshr_dn_cmo_op_s1_q[mshr_txreq_entry_idx_sx1],
                                                          mshr_txreq_wr_ptl_sx1):
                                        (mshr_txreq_is_rd_sx1?(mshr_sep_rd_sx[mshr_txreq_entry_idx_sx1]?chie_pkg::REQ_READNOSNPSEP:chie_pkg::REQ_READNOSNP):mshr_txreq_wr_ptl_sx1?chie_pkg::REQ_WRITENOSNPPTL:chie_pkg::REQ_WRITENOSNPFULL);
    assign mshr_txreq_size_sx1        = mshr_txreq_is_cmo_sx1 ? chie_pkg::SIZE_64B :
                                        (((mshr_wup_s1_q[mshr_txreq_entry_idx_sx1] & ((mshr_l3_alloc_s1_q[mshr_txreq_entry_idx_sx1]) | (~mshr_l3_alloc_s1_q[mshr_txreq_entry_idx_sx1] & (mshr_l3hit_sx8_q[mshr_txreq_entry_idx_sx1] | mshr_dat_old_get_s1_q[mshr_txreq_entry_idx_sx1])))) | (mshr_seq_s1_q[mshr_txreq_entry_idx_sx1]) | mshr_txreq_evict_wr_sx1 | mshr_txreq_icn_wr_sx1 |
                                          (mshr_txreq_is_rd_sx1 & mshr_tagfetch_issued_sx_q[mshr_txreq_entry_idx_sx1]))? chie_pkg::SIZE_64B : mshr_size_s1_q[mshr_txreq_entry_idx_sx1]);
    assign mshr_txreq_ns_sx1          = (mshr_ns_s1_q[mshr_txreq_entry_idx_sx1]);
    // Sec 15.2.2 (p.15-468, MUST) scopes "complete all snoop accesses to the
    // interface" to one Requester interface, so an entry's pending fan-out holds
    // only the interfaces it named -- Sec 15.1's (p.15-466) pair is per Requester.
    always_comb begin: mshr_snp_outstanding_comb_logic
        mshr_snp_outstanding_sx = {`RNF_NUM{1'b0}};
        for (int e = 0; e < `MSHR_ENTRIES_NUM; e = e + 1)
            if (mshr_snp_pending_sx[e])
                mshr_snp_outstanding_sx = mshr_snp_outstanding_sx | mshr_snp_bit_sx8_q[e];
    end
    assign mshr_txreq_allowretry_sx1  = (!mshr_retry_s1_q[mshr_txreq_entry_idx_sx1]);
    // Table 2-6 (SS2.3.1 p.2-48): Request Accepted where CompAck cannot be relied on to
    // show the Subordinate took the request -- no CompAck, or a ReadNoSnpSep's.
    assign mshr_txreq_order_sx1       = (((mshr_sn_order_s1_q[mshr_txreq_entry_idx_sx1] | mshr_sep_rd_sx[mshr_txreq_entry_idx_sx1]) &
                                          mshr_txreq_is_rd_sx1 & mshr_dmt_sx8_q[mshr_txreq_entry_idx_sx1])?chie_pkg::ORDER_RSVD:chie_pkg::ORDER_NONE);
    assign mshr_txreq_pcrdtype_sx1    = (mshr_retry_s1_q[mshr_txreq_entry_idx_sx1]?mshr_pcrdtype_s1_q[mshr_txreq_entry_idx_sx1]:'0);
    // Sec 2.9.3 (p.2-129, MUST): a ReadNoSnp or WriteNoSnp "generated within the
    // interconnect due to a Prefetch from Home or an eviction from the System
    // cache" carries EWA, Cacheable and Allocate all 1 and Device 0.
    // mshr_seq_s1_q = snoop-filter evict; mshr_txreq_evict_wr_sx1 = SLC victim,
    // which is the entry's write request rather than its own read -- told apart by
    // the same ready bit mshr_txreq_is_rd_sx1 selects the flit with, so neither the
    // attributes nor the Size can describe a flit other than the arbitrated one.
    assign mshr_txreq_evict_wr_sx1    = mshr_evict_pending_sx_q[mshr_txreq_entry_idx_sx1] & ~mshr_txreq_is_rd_sx1 & ~mshr_txreq_is_cmo_sx1;
    // The same eviction, reached the other way: an entry that is not a Write
    // request has no write data of its own, so a downstream write on its account
    // is the System cache line leaving. Sec 2.9.3 (p.2-128) preserves MemAttr only
    // for the request the Home is propagating, and this is not one.
    assign mshr_txreq_icn_wr_sx1      = ~mshr_txreq_is_rd_sx1 & ~mshr_txreq_is_cmo_sx1
                                      & ~( mshr_wrnosnp_s1_q[mshr_txreq_entry_idx_sx1]
                                         | mshr_wu_s1_q[mshr_txreq_entry_idx_sx1]
                                         | mshr_wb_s1_q[mshr_txreq_entry_idx_sx1]
                                         | mshr_wc_s1_q[mshr_txreq_entry_idx_sx1]
                                         | mshr_we_s1_q[mshr_txreq_entry_idx_sx1]);
    assign mshr_txreq_memattr_sx1     = (mshr_seq_s1_q[mshr_txreq_entry_idx_sx1] | mshr_txreq_evict_wr_sx1 | mshr_txreq_icn_wr_sx1) ? 4'b1101 : (mshr_memattr_s1_q[mshr_txreq_entry_idx_sx1]);
    // Sec 13.10.24 (p.13-430, MUST): DoDWT is "only applicable in WriteNoSnpFull,
    // WriteNoSnpPtl, and Combined Write requests from Home to Subordinate" and shares
    // the SnpAttr field, so the persistent CMO leg this entry also sends must clear it.
    assign mshr_txreq_dodwt_sx1       = (mshr_dwt_s2_q[mshr_txreq_entry_idx_sx1]) & ~mshr_txreq_is_cmo_sx1;
    assign mshr_txreq_tracetag_sx1    = mshr_tracetag_s1_q[mshr_txreq_entry_idx_sx1];
    // Sec 11.3.4 (p.11-366, MUST) binds the MPAM of a request to the Subordinate only
    // "where the request is generated by a request to the Home". A snoop-filter evict,
    // an SLC eviction and its write-back answer to none, so they have no label to
    // propagate -- and Sec 11.3 (p.11-365, MUST) then fixes what they must carry: "when
    // a sender does not want to use MPAM for a request, the MPAM values must be set to
    // default settings", Table 11-5 (p.11-366). Same three-term condition the MemAttr
    // and RSVDC above already take, for the same reason.
    assign mshr_txreq_mpam_sx1        = (mshr_seq_s1_q[mshr_txreq_entry_idx_sx1]
                                       | mshr_txreq_evict_wr_sx1
                                       | mshr_txreq_icn_wr_sx1)
                                      ? chie_pkg::mpam_default(mshr_txreq_ns_sx1)
                                      : mshr_mpam_s1_q[mshr_txreq_entry_idx_sx1];
    // A snoop-filter evict, an SLC eviction and its write-back answer to no
    // upstream request, so they carry no customer value -- the same three-term
    // condition Sec 2.9.3 (p.2-129) already puts on their MemAttr above.
    assign mshr_txreq_rsvdc_sx1       = (mshr_seq_s1_q[mshr_txreq_entry_idx_sx1]
                                       | mshr_txreq_evict_wr_sx1
                                       | mshr_txreq_icn_wr_sx1) ? '0
                                      : mshr_rsvdc_s1_q[mshr_txreq_entry_idx_sx1];

    //************************************************************************//

    //                      mshr txrspflit wrap logic

    //************************************************************************//

    always_comb begin: txrsp_wrap_other_ptr_comb_logic
        txrsp_wrap_other_ptr_vector = {`MSHR_ENTRIES_NUM{1'b0}};
        txrsp_wrap_other_ptr        = {`MSHR_ENTRIES_NUM{1'b0}};
        found_txrsp_wrap_other_ptr  = 1'b0;
        txrsp_wrap_other_idx        = {`MSHR_ENTRIES_WIDTH{1'b0}};

        for (int i = 1; i<`MSHR_ENTRIES_NUM; i=i+1)begin
            txrsp_wrap_other_ptr_vector[i] = txrsp_wrap_other_ptr_vector[i-1] | txrsp_wrap_other_vec[i-1];
        end

        for (int i = 0; i<`MSHR_ENTRIES_NUM; i=i+1)begin
            txrsp_wrap_other_ptr[i] = ~txrsp_wrap_other_ptr_vector[i] & txrsp_wrap_other_vec[i];
            if(txrsp_wrap_other_ptr[i] == 1'b1 & found_txrsp_wrap_other_ptr == 1'b0)begin
                txrsp_wrap_other_idx = i[`MSHR_ENTRIES_WIDTH-1:0];
                found_txrsp_wrap_other_ptr = 1'b1;
            end
            else begin
                txrsp_wrap_other_idx = txrsp_wrap_other_idx;
                found_txrsp_wrap_other_ptr = found_txrsp_wrap_other_ptr;
            end
        end
    end

    always_ff @(posedge clk or posedge rst)begin : mshr_txrsp_timing_logic
        if(rst == 1'b1) begin
            mshr_txrsp_valid_sx1_q  <= 1'b0;
            mshr_txrsp_txnid_sx1_q  <= '0;
            mshr_txrsp_idx_sx1_q    <= {`MSHR_ENTRIES_WIDTH{1'b0}};
        end
        else if(txrsp_wrap_ageq_vec[mshrageq_mshr_idx_sx2_q[0]])begin
            mshr_txrsp_valid_sx1_q  <= 1'b1;
            mshr_txrsp_txnid_sx1_q  <= mshr_txnid_s1_q[mshrageq_mshr_idx_sx2_q[0]];
            mshr_txrsp_idx_sx1_q    <= mshrageq_mshr_idx_sx2_q[0];
        end
        else if(txrsp_wrap_other_ptr[txrsp_wrap_other_idx])begin
            mshr_txrsp_valid_sx1_q  <= 1'b1;
            mshr_txrsp_txnid_sx1_q  <= mshr_txnid_s1_q[txrsp_wrap_other_idx];
            mshr_txrsp_idx_sx1_q    <= txrsp_wrap_other_idx;
        end
        else if(txrsp_mshr_won_sx1 && mshr_txrsp_valid_sx1_q)begin
            mshr_txrsp_valid_sx1_q  <= 1'b0;
            mshr_txrsp_txnid_sx1_q  <= '0;
            mshr_txrsp_idx_sx1_q    <= {`MSHR_ENTRIES_WIDTH{1'b0}};
        end
    end

    generate
        for(entry=0;
                entry<`MSHR_ENTRIES_NUM;
                entry=entry+1) begin : mshr_txrsp_entry_vec_sx1_comb_logic
            assign mshr_txrsp_entry_vec_sx1[entry]
                   = (mshr_txrsp_idx_sx1_q == entry) & mshr_txrsp_valid_sx1_q;
        end
    endgenerate

    assign mshr_txrsp_qos_sx1      = (mshr_qos_s1_q[mshr_txrsp_idx_sx1_q]);
    assign mshr_txrsp_tgtid_sx1    = (mshr_srcid_s1_q[mshr_txrsp_idx_sx1_q]);
    // Table 4-38 (SS4.7.2 p.4-218): a StashOnceSep* completes with CompStashDone.
    // Sec 2.6.2 step 4 (p.2-102) lets the Home "send a combined CompPersist response
    // to the Requester, instead of separate Comp and Persist responses".
    assign mshr_txrsp_persist_rsp_sx1 = mshr_cw_rdy_sx_q[mshr_txrsp_idx_sx1_q] & mshr_persist_rsp_s1_q[mshr_txrsp_idx_sx1_q];
    assign mshr_txrsp_opcode_sx1   = mshr_txrsp_persist_rsp_sx1?(mshr_ps_half_sent_sx_q[mshr_txrsp_idx_sx1_q]?chie_pkg::RSP_PERSIST:chie_pkg::RSP_COMPPERSIST):
                                     mshr_ps_half_rdy_sx_q[mshr_txrsp_idx_sx1_q]?
                                      (mshr_cw_s1_q[mshr_txrsp_idx_sx1_q]?chie_pkg::RSP_COMPCMO:chie_pkg::RSP_COMP):
                                     mshr_cw_rdy_sx_q[mshr_txrsp_idx_sx1_q]?
                                      (mshr_cw_s1_q[mshr_txrsp_idx_sx1_q]?chie_pkg::RSP_COMPCMO:chie_pkg::RSP_COMP):(mshr_rd_receipt_rdy_s2_q[mshr_txrsp_idx_sx1_q]?(mshr_sep_rd_sx[mshr_txrsp_idx_sx1_q]?chie_pkg::RSP_RESPSEPDATA:chie_pkg::RSP_READRECEIPT):(mshr_comp_rdy_s2_q[mshr_txrsp_idx_sx1_q] & mshr_dbid_rdy_s2_q[mshr_txrsp_idx_sx1_q])?chie_pkg::RSP_COMPDBIDRESP:mshr_comp_rdy_s2_q[mshr_txrsp_idx_sx1_q]?(mshr_stash_sep_s1_q[mshr_txrsp_idx_sx1_q]?(mshr_sd_comp_sent_sx_q[mshr_txrsp_idx_sx1_q]?chie_pkg::RSP_STASHDONE:chie_pkg::RSP_COMPSTASHDONE):chie_pkg::RSP_COMP):
                                     mshr_sd_comp_rdy_sx_q[mshr_txrsp_idx_sx1_q]?chie_pkg::RSP_COMP:(mshr_tagmatch_win_sx[mshr_txrsp_idx_sx1_q]?chie_pkg::RSP_TAGMATCH:
                                      (opennoc_hnf_pkg::hnf_ordered(mshr_order_s1_q[mshr_txrsp_idx_sx1_q])?chie_pkg::RSP_DBIDRESPORD:chie_pkg::RSP_DBIDRESP)));
    // Sec 9.1 (p.9-334): NDERR for "an attempt to use a transaction type that is not
    // supported", which Sec 9.4.4 (p.9-342, MUST) makes a Non-data Error -- the
    // transaction structure is intact, only its status says it was not serviced.
    // Table A-8 (p.A-488) gives ReadReceipt and DBIDResp a RespErr of 0, so a
    // status -- a Subordinate's included -- rides out on the Comp that follows,
    // never on the buffer grant or the request-accepted acknowledgement.
    assign mshr_txrsp_resperr_sx1  = ((mshr_txrsp_opcode_sx1 == chie_pkg::RSP_READRECEIPT) ||
                                      (mshr_txrsp_opcode_sx1 == chie_pkg::RSP_DBIDRESP) ||
                                      (mshr_txrsp_opcode_sx1 == chie_pkg::RSP_DBIDRESPORD)) ? chie_pkg::RESP_ERR_NORM_OK :
                                     mshr_err_s1_q[mshr_txrsp_idx_sx1_q] ? chie_pkg::RESP_ERR_NON_DATA :
                                     mshr_dn_resperr_s1_q[mshr_txrsp_idx_sx1_q][1] ? mshr_dn_resperr_s1_q[mshr_txrsp_idx_sx1_q] :
                                     (((mshr_cu_s1_q[mshr_txrsp_idx_sx1_q] | mshr_wrnosnp_s1_q[mshr_txrsp_idx_sx1_q]) & mshr_excl_s1_q[mshr_txrsp_idx_sx1_q] & (!mshr_excl_fail_s2_q[mshr_txrsp_idx_sx1_q]))? chie_pkg::RESP_ERR_EX_OK:chie_pkg::RESP_ERR_NORM_OK);
    // SS12.11.1 (p.12-386, MUST): TagMatch Resp is Fail for memory without MTE (SS12.11.3
    // p.12-387), Pass where the match was not performed, else accurate; Table 13-35
    // (p.13-437) reads Resp[0]=1 as Pass.
    assign mshr_txrsp_resp_sx1     = (mshr_txrsp_opcode_sx1 inside {chie_pkg::RSP_PERSIST, chie_pkg::RSP_STASHDONE}) ? chie_pkg::RESP_I :
                                     (mshr_txrsp_opcode_sx1 == chie_pkg::RSP_TAGMATCH)
                                   ? (((dbf_mshr_tagmatch_pass_sx[mshr_txrsp_idx_sx1_q] | mshr_excl_fail_s2_q[mshr_txrsp_idx_sx1_q]) &
                                       mshr_mte_mem[mshr_txrsp_idx_sx1_q]) ? chie_pkg::RESP_SC : chie_pkg::RESP_I) :
                                     ((mshr_cu_s1_q[mshr_txrsp_idx_sx1_q] | mshr_mu_s1_q[mshr_txrsp_idx_sx1_q] | mshr_cs_s1_q[mshr_txrsp_idx_sx1_q])?chie_pkg::RESP_UC_UD:chie_pkg::RESP_I);
    // CHI E.b Sec 2.5.9 (p.2-90, MUST): "A Comp response message sent separate from
    // a DBIDResp or DBIDRespOrd message for a Write transaction must include the
    // same DBID field value in the Comp and DBIDResp or DBIDRespOrd message." The
    // MSHR index IS that value where this Home granted the buffer itself; under DWT
    // it never did, so the Comp echoes the DBID the Subordinate granted. Sec 2.6.2 sets
    // CompStashDone's StashGroupID, like CompPersist's PGroupID, from the request's LPID bits.
    assign mshr_txrsp_dbid_sx1     = (mshr_txrsp_persist_rsp_sx1 ||
                                      (mshr_txrsp_opcode_sx1 == chie_pkg::RSP_TAGMATCH) ||
                                      (mshr_txrsp_opcode_sx1 == chie_pkg::RSP_COMPSTASHDONE) ||
                                      (mshr_txrsp_opcode_sx1 == chie_pkg::RSP_PERSIST) ||
                                      (mshr_txrsp_opcode_sx1 == chie_pkg::RSP_STASHDONE))
                                   ? {4'd0, mshr_pgroupid_s1_q[mshr_txrsp_idx_sx1_q]}
                                   : mshr_dwt_s2_q[mshr_txrsp_idx_sx1_q]
                                   ? mshr_dwt_dbid_s1_q[mshr_txrsp_idx_sx1_q]
                                   : {{(12-`MSHR_ENTRIES_WIDTH){1'b0}}, mshr_txrsp_idx_sx1_q};
    assign mshr_txrsp_tracetag_sx1 = mshr_tracetag_s1_q[mshr_txrsp_idx_sx1_q];

    //************************************************************************//

    //                      mshr txsnpflit wrap logic

    //************************************************************************//

    always_comb begin: txsnp_wrap_other_ptr_comb_logic
        txsnp_wrap_other_ptr_vector = {`MSHR_ENTRIES_NUM{1'b0}};
        txsnp_wrap_other_ptr        = {`MSHR_ENTRIES_NUM{1'b0}};
        found_txsnp_wrap_other_ptr  = 1'b0;
        txsnp_wrap_other_idx        = {`MSHR_ENTRIES_WIDTH{1'b0}};

        for (int i = 1; i<`MSHR_ENTRIES_NUM; i=i+1)begin
            txsnp_wrap_other_ptr_vector[i] = txsnp_wrap_other_ptr_vector[i-1] | txsnp_wrap_other_vec[i-1];
        end

        for (int i = 0; i<`MSHR_ENTRIES_NUM; i=i+1)begin
            txsnp_wrap_other_ptr[i] = ~txsnp_wrap_other_ptr_vector[i] & txsnp_wrap_other_vec[i];
            if(txsnp_wrap_other_ptr[i] == 1'b1 & found_txsnp_wrap_other_ptr == 1'b0)begin
                txsnp_wrap_other_idx = i[`MSHR_ENTRIES_WIDTH-1:0];
                found_txsnp_wrap_other_ptr = 1'b1;
            end
            else begin
                txsnp_wrap_other_idx = txsnp_wrap_other_idx;
                found_txsnp_wrap_other_ptr = found_txsnp_wrap_other_ptr;
            end
        end
    end

    always_ff @(posedge clk or posedge rst)begin : mshr_txsnp_timing_logic
        if(rst == 1'b1)begin
            mshr_txsnp_valid_sx1_q  <= 1'b0;
            mshr_txsnp_txnid_sx1_q  <= '0;
        end
        else if(txsnp_wrap_ageq_vec[mshrageq_mshr_idx_sx2_q[0]])begin
            mshr_txsnp_valid_sx1_q  <= 1'b1;
            mshr_txsnp_txnid_sx1_q  <= {{(12-`MSHR_ENTRIES_WIDTH){1'b0}}, mshrageq_mshr_idx_sx2_q[0]};
        end
        else if(txsnp_wrap_other_ptr[txsnp_wrap_other_idx])begin
            mshr_txsnp_valid_sx1_q  <= 1'b1;
            mshr_txsnp_txnid_sx1_q  <= {{(12-`MSHR_ENTRIES_WIDTH){1'b0}}, txsnp_wrap_other_idx};
        end
        else if(~txsnp_mshr_busy_sx1 && mshr_txsnp_valid_sx1_q)begin
            mshr_txsnp_valid_sx1_q  <= 1'b0;
            mshr_txsnp_txnid_sx1_q  <= '0;
        end
    end

    generate
        for(entry=0;
                entry<`MSHR_ENTRIES_NUM;
                entry=entry+1) begin : mshr_txsnp_entry_vec_sx1_comb_logic
            assign mshr_txsnp_entry_vec_sx1[entry]
                   = (mshr_txsnp_txnid_sx1_q == entry) & mshr_txsnp_valid_sx1_q;
        end
    endgenerate

    assign mshr_txsnp_qos_sx1      = (mshr_qos_s1_q[mshr_txsnp_entry_idx_sx1]);
    assign mshr_txsnp_fwdnid_sx1   = mshr_dct_sx8_q[mshr_txsnp_entry_idx_sx1]? (mshr_srcid_s1_q[mshr_txsnp_entry_idx_sx1]) : '0;
    assign mshr_txsnp_fwdtxnid_sx1 = mshr_dct_sx8_q[mshr_txsnp_entry_idx_sx1]? (mshr_txnid_s1_q[mshr_txsnp_entry_idx_sx1]) : '0;
    assign mshr_txsnp_opcode_sx1   = (mshr_dct_sx8_q[mshr_txsnp_entry_idx_sx1]?opennoc_hnf_pkg::hnf_snp_fwd_of(mshr_snpcode_sx8_q[mshr_txsnp_entry_idx_sx1]):mshr_snpcode_sx8_q[mshr_txsnp_entry_idx_sx1]);
    assign mshr_txsnp_ns_sx1       = (mshr_ns_s1_q[mshr_txsnp_entry_idx_sx1]);
    assign mshr_txsnp_rettosrc_sx1 = (mshr_retosrc_sx8_q[mshr_txsnp_entry_idx_sx1]);
    assign mshr_txsnp_tracetag_sx1 = mshr_tracetag_s1_q[mshr_txsnp_entry_idx_sx1];
    assign mshr_txsnp_mpam_sx1     = mshr_mpam_s1_q[mshr_txsnp_entry_idx_sx1];
    assign mshr_txsnp_rn_vec_sx1   = (mshr_snp_bit_sx8_q[mshr_txsnp_entry_idx_sx1]);
    assign mshr_txsnp_stash_vec_sx1    = (mshr_stash_bit_sx8_q[mshr_txsnp_entry_idx_sx1]);
    assign mshr_txsnp_stash_opcode_sx1 = (mshr_stash_snpcode_s1_q[mshr_txsnp_entry_idx_sx1]);
    assign mshr_txsnp_stash_lpid_sx1   = (mshr_stash_lpid_s1_q[mshr_txsnp_entry_idx_sx1]);

    //************************************************************************//

    //                      mshr request cpl wrap logic

    //************************************************************************//

    always_ff @(posedge clk or posedge rst)begin : cpl_rob_logic
        if(rst == 1'b1) begin
            cpl_rob <= 0;
        end
        else begin
            cpl_rob <= cpl_rob + 1'b1;
        end
    end

    always_comb begin: cpl_wrap_other_ptr_comb_logic
        cpl_wrap_other_ptr_vector   = {`MSHR_ENTRIES_NUM{1'b0}};
        cpl_wrap_other_ptr          = {`MSHR_ENTRIES_NUM{1'b0}};
        found_cpl_wrap_other_ptr    = 1'b0;
        cpl_wrap_other_idx          = {`MSHR_ENTRIES_WIDTH{1'b0}};
        for (int i = 1; i<`MSHR_ENTRIES_NUM; i=i+1)begin
            cpl_wrap_other_ptr_vector[i] = cpl_wrap_other_ptr_vector[i-1] | cpl_wrap_other_vec[i-1];
        end

        for (int i = 0; i<`MSHR_ENTRIES_NUM; i=i+1)begin
            cpl_wrap_other_ptr[i] = ~cpl_wrap_other_ptr_vector[i] & cpl_wrap_other_vec[i];
            if(cpl_wrap_other_ptr[i] == 1'b1 & found_cpl_wrap_other_ptr == 1'b0)begin
                cpl_wrap_other_idx = i[`MSHR_ENTRIES_WIDTH-1:0];
                found_cpl_wrap_other_ptr = 1'b1;
            end
            else begin
                cpl_wrap_other_idx = cpl_wrap_other_idx;
                found_cpl_wrap_other_ptr = found_cpl_wrap_other_ptr;
            end
        end
    end

    // SS7.1.1 (p.7-295) makes a Data Pull a Read of the stashed line, and Table 7-2
    // (p.7-295) names which -- "which is how the Home must treat it". Presented to
    // the cache pipeline in place of the Stash request's own opcode, and on behalf of
    // the Stash target rather than the Requester, so that one pass fetches the line,
    // records the target in the snoop filter as the holder it now is, and elects the
    // Table 4-33 (p.4-211) response state. The entry's own opcode is untouched: what
    // it still owes the Requester is decided from that.
    always_ff @(posedge clk or posedge rst)begin : mshr_l3_timing_logic
        if(rst == 1'b1) begin
            mshr_l3_req_en_sx1_q     <= 1'b0;
            mshr_l3_fill_sx1_q       <= 1'b0;
            mshr_l3_dn_err_sx1_q     <= 1'b0;
            mshr_l3_alloc_sx1_q      <= 1'b0;
            mshr_l3_rnf_sx1_q        <= {CHIE_NID_WIDTH_PARAM{1'b0}};
            mshr_l3_opcode_sx1_q     <= chie_pkg::REQ_REQLCRDRETURN;
            mshr_l3_snoopme_sx1_q    <= 1'b0;
            mshr_l3_stash_nid_sx1_q  <= '0;
            mshr_l3_stash_v_sx1_q    <= 1'b0;
            mshr_l3_entry_idx_sx1_q  <= {`MSHR_ENTRIES_WIDTH{1'b0}};
            mshr_l3_fill_dirty_sx1_q <= 1'b0;
        end
        else if(cpl_wrap_ageq_vec[mshrageq_mshr_idx_sx2_q[0]])begin
            mshr_l3_req_en_sx1_q     <= 1'b1;
            mshr_l3_fill_sx1_q       <= (!l3_rd_rdy_s2_q[mshrageq_mshr_idx_sx2_q[0]]);
            mshr_l3_dn_err_sx1_q     <= mshr_dn_resperr_s1_q[mshrageq_mshr_idx_sx2_q[0]][1];
            mshr_l3_alloc_sx1_q      <= mshr_l3_alloc_s1_q[mshrageq_mshr_idx_sx2_q[0]];
            mshr_l3_rnf_sx1_q        <= mshr_stash_pull_pend_sx_q[mshrageq_mshr_idx_sx2_q[0]] ? mshr_stash_pull_srcid_s1_q[mshrageq_mshr_idx_sx2_q[0]]
                                                                      : (mshr_srcid_s1_q[mshrageq_mshr_idx_sx2_q[0]]);
            mshr_l3_opcode_sx1_q     <= mshr_stash_pull_pend_sx_q[mshrageq_mshr_idx_sx2_q[0]] ? mshr_stash_pull_rd_s1_q[mshrageq_mshr_idx_sx2_q[0]]
                                                                      : (mshr_opcode_s1_q[mshrageq_mshr_idx_sx2_q[0]]);
            mshr_l3_snoopme_sx1_q    <= (mshr_snoopme_s1_q[mshrageq_mshr_idx_sx2_q[0]]);
            mshr_l3_stash_nid_sx1_q  <= (mshr_stash_nid_s1_q[mshrageq_mshr_idx_sx2_q[0]]);
            mshr_l3_stash_v_sx1_q    <= (mshr_stash_v_s1_q[mshrageq_mshr_idx_sx2_q[0]]);
            mshr_l3_entry_idx_sx1_q  <= mshrageq_mshr_idx_sx2_q[0];
            mshr_l3_fill_dirty_sx1_q <= (mshr_snp_d_s1_q[mshrageq_mshr_idx_sx2_q[0]] | mshr_rn_dat_get_d_s1_q[mshrageq_mshr_idx_sx2_q[0]] | mshr_l3hit_d_sx8_q[mshrageq_mshr_idx_sx2_q[0]])&(!l3_rd_rdy_s2_q[mshrageq_mshr_idx_sx2_q[0]]);
        end
        else if(cpl_wrap_other_vec[cpl_rob])begin
            mshr_l3_req_en_sx1_q     <= 1'b1;
            mshr_l3_fill_sx1_q       <= (!l3_rd_rdy_s2_q[cpl_rob]);
            mshr_l3_dn_err_sx1_q     <= mshr_dn_resperr_s1_q[cpl_rob][1];
            mshr_l3_alloc_sx1_q      <= mshr_l3_alloc_s1_q[cpl_rob];
            mshr_l3_rnf_sx1_q        <= mshr_stash_pull_pend_sx_q[cpl_rob] ? mshr_stash_pull_srcid_s1_q[cpl_rob]
                                                                      : (mshr_srcid_s1_q[cpl_rob]);
            mshr_l3_opcode_sx1_q     <= mshr_stash_pull_pend_sx_q[cpl_rob] ? mshr_stash_pull_rd_s1_q[cpl_rob]
                                                                      : (mshr_opcode_s1_q[cpl_rob]);
            mshr_l3_snoopme_sx1_q    <= (mshr_snoopme_s1_q[cpl_rob]);
            mshr_l3_stash_nid_sx1_q  <= (mshr_stash_nid_s1_q[cpl_rob]);
            mshr_l3_stash_v_sx1_q    <= (mshr_stash_v_s1_q[cpl_rob]);
            mshr_l3_entry_idx_sx1_q  <= cpl_rob;
            mshr_l3_fill_dirty_sx1_q <= (mshr_snp_d_s1_q[cpl_rob] | mshr_rn_dat_get_d_s1_q[cpl_rob] | mshr_l3hit_d_sx8_q[cpl_rob])&(!l3_rd_rdy_s2_q[cpl_rob]);
        end
        else if(cpl_wrap_other_ptr[cpl_wrap_other_idx])begin
            mshr_l3_req_en_sx1_q     <= 1'b1;
            mshr_l3_fill_sx1_q       <= (!l3_rd_rdy_s2_q[cpl_wrap_other_idx]);
            mshr_l3_dn_err_sx1_q     <= mshr_dn_resperr_s1_q[cpl_wrap_other_idx][1];
            mshr_l3_alloc_sx1_q      <= mshr_l3_alloc_s1_q[cpl_wrap_other_idx];
            mshr_l3_rnf_sx1_q        <= mshr_stash_pull_pend_sx_q[cpl_wrap_other_idx] ? mshr_stash_pull_srcid_s1_q[cpl_wrap_other_idx]
                                                                      : (mshr_srcid_s1_q[cpl_wrap_other_idx]);
            mshr_l3_opcode_sx1_q     <= mshr_stash_pull_pend_sx_q[cpl_wrap_other_idx] ? mshr_stash_pull_rd_s1_q[cpl_wrap_other_idx]
                                                                      : (mshr_opcode_s1_q[cpl_wrap_other_idx]);
            mshr_l3_snoopme_sx1_q    <= (mshr_snoopme_s1_q[cpl_wrap_other_idx]);
            mshr_l3_stash_nid_sx1_q  <= (mshr_stash_nid_s1_q[cpl_wrap_other_idx]);
            mshr_l3_stash_v_sx1_q    <= (mshr_stash_v_s1_q[cpl_wrap_other_idx]);
            mshr_l3_entry_idx_sx1_q  <= cpl_wrap_other_idx;
            mshr_l3_fill_dirty_sx1_q <= (mshr_snp_d_s1_q[cpl_wrap_other_idx] | mshr_rn_dat_get_d_s1_q[cpl_wrap_other_idx] | mshr_l3hit_d_sx8_q[cpl_wrap_other_idx])&(!l3_rd_rdy_s2_q[cpl_wrap_other_idx]);
        end
        else if(!l3_mshr_wr_op_sx7_q && mshr_l3_req_en_sx1_q)begin
            mshr_l3_req_en_sx1_q     <= 1'b0;
            mshr_l3_fill_sx1_q       <= 1'b0;
            mshr_l3_dn_err_sx1_q     <= 1'b0;
            mshr_l3_alloc_sx1_q      <= 1'b0;
            mshr_l3_rnf_sx1_q        <= {CHIE_NID_WIDTH_PARAM{1'b0}};
            mshr_l3_opcode_sx1_q     <= chie_pkg::REQ_REQLCRDRETURN;
            mshr_l3_snoopme_sx1_q    <= 1'b0;
            mshr_l3_stash_nid_sx1_q  <= '0;
            mshr_l3_stash_v_sx1_q    <= 1'b0;
            mshr_l3_entry_idx_sx1_q  <= {`MSHR_ENTRIES_WIDTH{1'b0}};
            mshr_l3_fill_dirty_sx1_q <= 1'b0;
        end
    end

    generate
        for(entry=0;
                entry<`MSHR_ENTRIES_NUM;
                entry=entry+1) begin : mshr_l3_entry_vec_sx1_comb_logic
            assign mshr_l3_entry_vec_sx1[entry]
                   = (mshr_l3_entry_idx_sx1_q == entry) & mshr_l3_req_en_sx1_q;
        end
    endgenerate

    //************************************************************************//

    //                      mshr txdatflit wrap logic

    //************************************************************************//

    // The flit follows the direction latched with the buffer read that won
    // arbitration. mshr_rn_data_busy_sx_q cannot stand in for it: it is a property
    // of the ENTRY, cleared three stages later by the send itself, so an entry that
    // owes both a CompData and a NonCopyBackWrData reports RN for both.
    always_comb begin
        // SS2.6 step 6 (p.2-110): a Data Pull's read data carries the Snoop response's
        // SrcID as TgtID and its DBID as TxnID, so it reaches the Stash target under
        // the identifier that target nominated rather than the Requester's.
        mshr_txdat_stash_pull_sx2 = mshr_stash_pull_s1_q[txdat_mshr_rd_idx_sx2] &
                                    mshr_stash_pull_issued_sx_q[txdat_mshr_rd_idx_sx2];
        mshr_txdat_tgtid_sx2   = (txdat_mshr_rd_to_rn_sx2?
                                  (mshr_txdat_stash_pull_sx2? mshr_stash_pull_srcid_s1_q[txdat_mshr_rd_idx_sx2]
                                                            : mshr_srcid_s1_q[txdat_mshr_rd_idx_sx2])
                                  :SNF_NID_PARAM[chie_pkg::NID_WIDTH-1:0]);
        mshr_txdat_txnid_sx2   = (txdat_mshr_rd_to_rn_sx2?
                                  (mshr_txdat_stash_pull_sx2? mshr_stash_pull_txnid_s1_q[txdat_mshr_rd_idx_sx2]
                                                            : mshr_txnid_s1_q[txdat_mshr_rd_idx_sx2])
                                  :mshr_dbid_s1_q[txdat_mshr_rd_idx_sx2]);
        mshr_txdat_opcode_sx2  = (txdat_mshr_rd_to_rn_sx2?chie_pkg::DAT_COMPDATA:chie_pkg::DAT_NONCOPYBACKWRDATA);
        mshr_txdat_resp_sx2    = (txdat_mshr_rd_to_rn_sx2?((mshr_snp_d_s1_q[txdat_mshr_rd_idx_sx2]&mshr_ru_s1_q[txdat_mshr_rd_idx_sx2])?chie_pkg::RESP_UC_PD:mshr_l3_resp_sx8_q[txdat_mshr_rd_idx_sx2]):chie_pkg::RESP_I);
        // Table 9-7 (Sec 9.4.3 p.9-340, MUST): a Write transaction's data packets
        // carry OK or DERR only. An NDERR is the Completer's verdict on the access,
        // so it rides out upstream on the Comp and never on the NonCopyBackWrData
        // the Home sends its Subordinate.
        mshr_txdat_rd_resperr_live_sx2 =
                                 mshr_err_s1_q[txdat_mshr_rd_idx_sx2] ? chie_pkg::RESP_ERR_NON_DATA :
                                 mshr_dn_resperr_s1_q[txdat_mshr_rd_idx_sx2][1] ? mshr_dn_resperr_s1_q[txdat_mshr_rd_idx_sx2] :
                                 ((mshr_excl_s1_q[txdat_mshr_rd_idx_sx2] & ~mshr_excl_noexok_s1_q[txdat_mshr_rd_idx_sx2] & (~mshr_excl_fail_s2_q[txdat_mshr_rd_idx_sx2]))? chie_pkg::RESP_ERR_EX_OK:chie_pkg::RESP_ERR_NORM_OK);
        mshr_txdat_resperr_sx2 = ~txdat_mshr_rd_to_rn_sx2 ? chie_pkg::RESP_ERR_NORM_OK :
                                 mshr_rd_resperr_held_v_sx_q[txdat_mshr_rd_idx_sx2] ? mshr_rd_resperr_held_sx_q[txdat_mshr_rd_idx_sx2] :
                                 mshr_txdat_rd_resperr_live_sx2;
        mshr_txdat_dbid_sx2    = {{(12-`MSHR_ENTRIES_WIDTH){1'b0}}, txdat_mshr_rd_idx_sx2};
        // Sec 2.10.6 (p.2-139, MUST): "The CCID field must match the value of
        // Addr[5:4] of the original request." For the write of an evicted line that
        // is the Home's own request, whose address is the start of the line.
        mshr_txdat_ccid_sx2    = (~txdat_mshr_rd_to_rn_sx2 & mshr_evict_pending_sx_q[txdat_mshr_rd_idx_sx2]) ? 2'b00 :
                                 mshr_addr_s1_q[txdat_mshr_rd_idx_sx2][5:4];
        // Sec 11.5.1 (p.11-368, MUST): each packet also reflects the received packet it
        // answers -- write data the Subordinate's DBIDResp, a Data Pull's read data the
        // Snoop response that asked for it. The request's own bit is kept.
        mshr_txdat_tracetag_sx2 = mshr_tracetag_s1_q[txdat_mshr_rd_idx_sx2] |
                                  (txdat_mshr_rd_to_rn_sx2 ?
                                   (mshr_txdat_stash_pull_sx2 & mshr_stash_pull_tracetag_s1_q[txdat_mshr_rd_idx_sx2]) :
                                   mshr_dn_dbid_tracetag_s1_q[txdat_mshr_rd_idx_sx2]);
    end

    always_comb begin: txdat_wrap_other_ptr_comb_logic
        txdat_wrap_other_ptr_vector = {`MSHR_ENTRIES_NUM{1'b0}};
        txdat_wrap_other_ptr        = {`MSHR_ENTRIES_NUM{1'b0}};
        found_txdat_wrap_other_ptr  = 1'b0;
        txdat_wrap_other_idx        = {`MSHR_ENTRIES_WIDTH{1'b0}};

        for (int i = 1; i<`MSHR_ENTRIES_NUM; i=i+1)begin
            txdat_wrap_other_ptr_vector[i] = txdat_wrap_other_ptr_vector[i-1] | txdat_wrap_other_vec[i-1];
        end

        for (int i = 0; i<`MSHR_ENTRIES_NUM; i=i+1)begin
            txdat_wrap_other_ptr[i] = ~txdat_wrap_other_ptr_vector[i] & txdat_wrap_other_vec[i];
            if(txdat_wrap_other_ptr[i] == 1'b1 & found_txdat_wrap_other_ptr == 1'b0)begin
                txdat_wrap_other_idx = i[`MSHR_ENTRIES_WIDTH-1:0];
                found_txdat_wrap_other_ptr = 1'b1;
            end
            else begin
                txdat_wrap_other_idx = txdat_wrap_other_idx;
                found_txdat_wrap_other_ptr = found_txdat_wrap_other_ptr;
            end
        end
    end

    // The error fill: one pulse per errored read at its allocation, carrying no data
    // -- Sec 9.5's (p.9-347) rule that unusable data must not be consumed applies to
    // a Non-data Error the same way, and Sec 9.4.4 (p.9-342, MUST) asks only that the
    // packets be sent. Registered so it lands the cycle mshr_txdat_rn_rdy is set.
    // Sec 2.3.3 (p.2-69) lets the Home wait for the write data before returning an
    // Atomic's CompData, and that data lands in the same buffer entry the fill
    // uses, so an Atomic's error fill follows its last write beat; a read's and a
    // Write Zero's are requested at allocation, neither owing any. One fill per
    // cycle, held per entry until served.

    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin : mshr_home_fill_pend_logic
            assign mshr_home_fill_req_sx[entry] = (mshr_errrd_s1_q[entry] &
                   (mshr_errwrdat_s1_q[entry] ? (mshr_dat_entry_vec_s1_q[entry] & mshr_dat_new_get_s1_q[entry])
                                              : mshr_can_alloc_entry_s1_q[entry]))
                 | (mshr_wrzero_s1_q[entry] & mshr_can_alloc_entry_s1_q[entry]);
            always_ff @(posedge clk or posedge rst)begin : mshr_home_fill_pend_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_home_fill_pend_sx_q[entry] <= 1'b0;
                else if(mshr_home_fill_req_sx[entry])
                    mshr_home_fill_pend_sx_q[entry] <= 1'b1;
                else if(mshr_dbf_home_fill_valid_sx1_q && mshr_dbf_home_fill_idx_sx1_q == entry[`MSHR_ENTRIES_WIDTH-1:0])
                    mshr_home_fill_pend_sx_q[entry] <= 1'b0;
                else
                    ;
            end
        end
    endgenerate

    // Table 4-39 (p.4-219) gives a Write Zero a WriteData response of None, so the
    // write-data event every downstream arm gates on has no RXDAT flit to come
    // from. It is raised here instead, one entry per cycle and never in a cycle a
    // real flit is using the decode below -- and only once the Home-sourced line
    // is actually in the buffer, so nothing reads the entry before it is written.
    generate
        for(entry=0;entry<`MSHR_ENTRIES_NUM;entry=entry+1) begin : mshr_wrzero_dat_pend_logic
            assign mshr_wrzero_dat_taken_sx[entry] = mshr_wrzero_inject_sx &
                   (mshr_wrzero_inject_idx_sx == entry[`MSHR_ENTRIES_WIDTH-1:0]);
            always_ff @(posedge clk or posedge rst)begin : mshr_wrzero_dat_pend_sx_q_timing_logic
                if(rst == 1'b1)
                    mshr_wrzero_dat_pend_sx_q[entry] <= 1'b0;
                else if(mshr_dbf_home_fill_valid_sx1_q & mshr_wrzero_s1_q[entry] &
                        (mshr_dbf_home_fill_idx_sx1_q == entry[`MSHR_ENTRIES_WIDTH-1:0]))
                    mshr_wrzero_dat_pend_sx_q[entry] <= 1'b1;
                else if(mshr_wrzero_dat_taken_sx[entry] | mshr_can_retire_entry_sx1[entry])
                    mshr_wrzero_dat_pend_sx_q[entry] <= 1'b0;
                else
                    ;
            end
        end
    endgenerate

    always_comb begin : mshr_wrzero_inject_pick
        mshr_wrzero_inject_sx     = 1'b0;
        mshr_wrzero_inject_idx_sx = {`MSHR_ENTRIES_WIDTH{1'b0}};
        for(int i=`MSHR_ENTRIES_NUM-1;i>=0;i=i-1) begin
            if(mshr_wrzero_dat_pend_sx_q[i] && !li_mshr_rxdat_valid_s0) begin
                mshr_wrzero_inject_sx     = 1'b1;
                mshr_wrzero_inject_idx_sx = i[`MSHR_ENTRIES_WIDTH-1:0];
            end
        end
    end

    always_comb begin : mshr_home_fill_pick
        mshr_home_fill_pick_valid_sx = 1'b0;
        mshr_home_fill_pick_idx_sx   = {`MSHR_ENTRIES_WIDTH{1'b0}};
        for(int i=`MSHR_ENTRIES_NUM-1;i>=0;i=i-1) begin
            if(mshr_home_fill_pend_sx_q[i] && !(mshr_dbf_home_fill_valid_sx1_q && mshr_dbf_home_fill_idx_sx1_q == i[`MSHR_ENTRIES_WIDTH-1:0])) begin
                mshr_home_fill_pick_valid_sx = 1'b1;
                mshr_home_fill_pick_idx_sx   = i[`MSHR_ENTRIES_WIDTH-1:0];
            end
        end
    end

    // Sec 4.2.5 (p.4-187, MUST): an Atomic's inbound data is its outbound Size -- half
    // of it for AtomicCompare (Table 2-16 p.2-137) -- with the byte enables asserted
    // for exactly those bytes, in the one packet that holds the address.
    always_comb begin : mshr_atm_rd_shape
        int unsigned atm_len, atm_off;
        atm_len = chie_pkg::atomic_elem_bytes(mshr_atomic_op_s1_q[mshr_dbf_rd_idx_sx1_q],
                                              mshr_size_s1_q[mshr_dbf_rd_idx_sx1_q]);
        atm_off = {26'd0, mshr_addr_s1_q[mshr_dbf_rd_idx_sx1_q][`CACHE_BLOCK_OFFSET-1:0]};
        mshr_dbf_rd_atm_sx1 = mshr_dbf_rd_valid_sx1_q & mshr_dbf_rd_to_rn_sx1_q &
                              mshr_atomicrd_s1_q[mshr_dbf_rd_idx_sx1_q];
        for (int unsigned b = 0; b < `CACHE_BE_WIDTH; b = b + 1)
            mshr_dbf_rd_atm_be_sx1[b] = (b >= atm_off) & (b < atm_off + atm_len);
        // SS4.2.5 (p.4-187): the outbound operand of an Atomic passed on is its whole Size.
        mshr_dbf_rd_atm_fwd_sx1 = mshr_dbf_rd_valid_sx1_q & ~mshr_dbf_rd_to_rn_sx1_q &
                                  mshr_atm_fwd_s1_q[mshr_dbf_rd_idx_sx1_q];
        mshr_dbf_rd_atm_pe_sx1 = chie_pkg::pkt_mask(mshr_addr_s1_q[mshr_dbf_rd_idx_sx1_q][`CACHE_BLOCK_OFFSET-1:0],
                                                    mshr_dbf_rd_atm_fwd_sx1 ? mshr_size_s1_q[mshr_dbf_rd_idx_sx1_q] : chie_pkg::SIZE_1B);
    end

    // Sec 2.10.4 (p.2-136): the packets a read owes follow its Size and the data
    // bus width, and DataID follows Addr[5:4] -- not what the buffer happens to
    // hold. A line read out of the L3 fills it whole, so a sub-line read served
    // from one would otherwise emit every packet of the line for a sub-line transfer.
    //
    // Keyed on the request opcode, not on Size alone: Table 4-1 (Sec 4.2.1 p.4-165)
    // pins every other read at Size=64, and a Stash Data Pull's completion is a
    // whole line whatever its entry's own Size says -- masking by Size cut one to a
    // single packet and hung the Requester (CHI-OpenNoC#248, reverted by #253).
    // SS12.10 (p.12-385): a request carrying the Requester's data carries its TagOp; one
    // the Home sources carries Update where it holds Dirty tags ("WriteNoSnp with TagOp
    // Update must be used"), every TU bit asserted on a Full write (SS12.5.2 p.12-379).
    assign mshr_txreq_passthru_sx1 = ~mshr_txreq_evict_wr_sx1 & ~mshr_txreq_icn_wr_sx1 &
                                     (mshr_wrnosnp_s1_q[mshr_txreq_entry_idx_sx1] | mshr_dwt_s2_q[mshr_txreq_entry_idx_sx1] |
                                      (mshr_wu_s1_q[mshr_txreq_entry_idx_sx1] & ~mshr_wup_s1_q[mshr_txreq_entry_idx_sx1] &
                                       ~mshr_l3_alloc_s1_q[mshr_txreq_entry_idx_sx1] & ~mshr_wuf_seq[mshr_txreq_entry_idx_sx1]));
    always_comb begin : mshr_txreq_tagop_comb
        logic                           ptl;
        logic [`MSHR_ENTRIES_WIDTH-1:0] e;
        e   = mshr_txreq_entry_idx_sx1;
        ptl = mshr_txreq_opcode_sx1 inside {chie_pkg::REQ_WRITENOSNPPTL, chie_pkg::REQ_WRITENOSNPPTLCLEANSH,
                                            chie_pkg::REQ_WRITENOSNPPTLCLEANINV, chie_pkg::REQ_WRITENOSNPPTLCLEANSHPERSEP};
        mshr_txreq_tagop_sx1 = chie_pkg::TAGOP_INVALID;
        // Table 12-2 (p.12-389): a CMO and a WriteNoSnpZero take TagOp Invalid only.
        if (mshr_txreq_is_cmo_sx1 | mshr_txreq_zero_sx1)
            mshr_txreq_tagop_sx1 = chie_pkg::TAGOP_INVALID;
        else if (mshr_txreq_is_rd_sx1) begin
            if (mshr_needs_tags[e])
                mshr_txreq_tagop_sx1 = opennoc_hnf_pkg::hnf_dn_rd_tagop(mshr_tagop_s1_q[e], mshr_dmt_sx8_q[e],
                                                                        mshr_txreq_size_sx1, mshr_memattr_s1_q[e]);
        end
        else if (mshr_txreq_passthru_sx1)
            mshr_txreq_tagop_sx1 = opennoc_hnf_pkg::hnf_dn_wr_tagop(mshr_tagop_s1_q[e], ~ptl, mshr_memattr_s1_q[e]);
        else if ((dbf_mshr_tags_dirty_sx[e] && (ptl ? dbf_mshr_tags_any_sx[e] : dbf_mshr_tags_full_sx[e])) ||
                 (~mshr_txreq_evict_wr_sx1 && ~mshr_txreq_icn_wr_sx1 && mshr_tagop_update[e] &&
                  (mshr_wu_s1_q[e] | mshr_wb_s1_q[e] | mshr_wc_s1_q[e])))
            mshr_txreq_tagop_sx1 = chie_pkg::TAGOP_UPDATE;
        // A Match owing memory no Dirty tags is forwarded, a WriteUniquePtl's only while its
        // data is the Requester's alone, as the match follows its BE (SS12.5.2 p.12-379).
        else if (~mshr_txreq_evict_wr_sx1 && ~mshr_txreq_icn_wr_sx1 && mshr_tagop_match_s1_q[e] && ~mshr_atomic_s1_q[e] &&
                 (mshr_wuf_seq[e] ||
                  (mshr_wup_s1_q[e] && ~mshr_l3_alloc_s1_q[e] && ~mshr_l3hit_sx8_q[e] && ~(|mshr_snp_getid_s1_q[e]))))
            mshr_txreq_tagop_sx1 = chie_pkg::TAGOP_MATCH;
    end

    // SS12.11.3 (p.12-387, MUST): a Non-cacheable or Device read is answered Invalid.
    always_comb begin : mshr_dbf_rd_tagop_comb
        // SS12.9.3 (p.12-384): a Data Pull returns the Clean tags the Home holds.
        mshr_dbf_rd_tagop_sx1    = mshr_rd_owes_tags[mshr_dbf_rd_idx_sx1_q] ? mshr_tagop_s1_q[mshr_dbf_rd_idx_sx1_q] :
                                   (mshr_stash_pull_s1_q[mshr_dbf_rd_idx_sx1_q] & mshr_stash_pull_issued_sx_q[mshr_dbf_rd_idx_sx1_q] &
                                    mshr_dbf_rd_to_rn_sx1_q & mshr_mte_mem[mshr_dbf_rd_idx_sx1_q]) ? chie_pkg::TAGOP_TRANSFER
                                                                                                   : chie_pkg::TAGOP_INVALID;
        // SS12.5.1 (p.12-378): a Match request's data is Invalid when the write was canceled,
        // and an Update request's may be Invalid. A Full write's Update asserts every TU bit
        // (SS12.5.2 p.12-379), so a line whose tags are not all held goes Invalid.
        mshr_dbf_rd_dn_tagop_sx1 = (((mshr_dn_wr_tagop_q[mshr_dbf_rd_idx_sx1_q] == chie_pkg::TAGOP_MATCH) && mshr_cancel_s1_q[mshr_dbf_rd_idx_sx1_q]) ||
                                    ((mshr_dn_wr_tagop_q[mshr_dbf_rd_idx_sx1_q] == chie_pkg::TAGOP_UPDATE) && mshr_dn_wr_full_q[mshr_dbf_rd_idx_sx1_q] &&
                                     ~dbf_mshr_tags_full_sx[mshr_dbf_rd_idx_sx1_q]))
                                 ? chie_pkg::TAGOP_INVALID : mshr_dn_wr_tagop_q[mshr_dbf_rd_idx_sx1_q];
    end

    always_comb begin : mshr_dbf_rd_pe_comb
        if ((mshr_opcode_s1_q[mshr_dbf_rd_idx_sx1_q] == chie_pkg::REQ_READNOSNP) ||
            (mshr_opcode_s1_q[mshr_dbf_rd_idx_sx1_q] == chie_pkg::REQ_READNOSNPSEP))
            mshr_dbf_rd_pe_sx1 = chie_pkg::pkt_mask(mshr_addr_s1_q[mshr_dbf_rd_idx_sx1_q][`CACHE_BLOCK_OFFSET-1:0],
                                                    mshr_size_s1_q[mshr_dbf_rd_idx_sx1_q]);
        else
            mshr_dbf_rd_pe_sx1 = '1;
    end

    // The record hnf_data_buffer executes the operation from, written with the entry.
    always_comb begin : mshr_atm_record
        mshr_dbf_atm_set_s0 = li_mshr_rxreq_atomic_s0 & (|mshr_can_alloc_entry_s0);
        mshr_dbf_atm_idx_s0 = mshr_entry_idx_alloc_s0;
        mshr_dbf_atm_op_s0  = li_mshr_rxreq_atomic_op_s0;
        mshr_dbf_atm_off_s0 = li_mshr_rxreq_addr_s0[`CACHE_BLOCK_OFFSET-1:0];
        mshr_dbf_atm_len_s0 = 7'(chie_pkg::atomic_elem_bytes(li_mshr_rxreq_atomic_op_s0,
                                                             li_mshr_rxreq_size_s0));
        mshr_dbf_atm_end_s0 = li_mshr_rxreq_endian_s0;
    end

    always_ff @(posedge clk or posedge rst)begin : mshr_dbf_home_fill_timing_logic
        if(rst == 1'b1) begin
            mshr_dbf_home_fill_valid_sx1_q <= 1'b0;
            mshr_dbf_home_fill_idx_sx1_q   <= {`MSHR_ENTRIES_WIDTH{1'b0}};
            mshr_dbf_home_fill_be_sx1_q    <= '0;
            mshr_dbf_home_fill_pe_sx1_q    <= '0;
        end
        else begin
            mshr_dbf_home_fill_valid_sx1_q <= mshr_home_fill_pick_valid_sx;
            mshr_dbf_home_fill_idx_sx1_q   <= mshr_home_fill_pick_idx_sx;
            // A Write Zero's line of zeros and an errored ReadNoSnpSep's are the two
            // Home-sourced fills, and both are whole lines. An Atomic's return extent
            // is shaped on the read instead (mshr_dbf_rd_atm_be_sx1).
            mshr_dbf_home_fill_be_sx1_q    <= {`CACHE_BE_WIDTH{1'b1}};
            mshr_dbf_home_fill_pe_sx1_q    <= '1;
        end
    end

    // The RN-bound read is taken first where an entry owes both, and the read retires
    // the ready bit of the destination latched here, not of whichever is set by then.
    always_ff @(posedge clk or posedge rst)begin : mshr_dbf_rd_timing_logic
        if(rst == 1'b1) begin
            mshr_dbf_rd_valid_sx1_q <= 1'b0;
            mshr_dbf_rd_idx_sx1_q   <= {`MSHR_ENTRIES_WIDTH{1'b0}};
            mshr_dbf_rd_to_rn_sx1_q <= 1'b0;
        end
        else if(txdat_wrap_ageq_vec[mshrageq_mshr_idx_sx2_q[0]])begin
            mshr_dbf_rd_valid_sx1_q <= 1'b1;
            mshr_dbf_rd_idx_sx1_q   <= mshrageq_mshr_idx_sx2_q[0];
            mshr_dbf_rd_to_rn_sx1_q <= mshr_txdat_rn_rdy_sx_q[mshrageq_mshr_idx_sx2_q[0]];
        end
        else if(txdat_wrap_other_ptr[txdat_wrap_other_idx])begin
            mshr_dbf_rd_valid_sx1_q <= 1'b1;
            mshr_dbf_rd_idx_sx1_q   <= txdat_wrap_other_idx;
            mshr_dbf_rd_to_rn_sx1_q <= mshr_txdat_rn_rdy_sx_q[txdat_wrap_other_idx];
        end
        else if(!txdat_mshr_busy_sx && mshr_dbf_rd_valid_sx1_q)begin
            mshr_dbf_rd_valid_sx1_q <= 1'b0;
            mshr_dbf_rd_idx_sx1_q   <= {`MSHR_ENTRIES_WIDTH{1'b0}};
            mshr_dbf_rd_to_rn_sx1_q <= 1'b0;
        end
    end

    generate
        for(entry=0;
                entry<`MSHR_ENTRIES_NUM;
                entry=entry+1) begin : mshr_dbf_rd_entry_sx1_comb_logic
            assign mshr_dbf_rd_entry_sx1[entry]
                   = (mshr_dbf_rd_idx_sx1_q == entry) & mshr_dbf_rd_valid_sx1_q;
            assign mshr_dbf_home_fill_entry_sx1[entry] = (mshr_dbf_home_fill_idx_sx1_q == entry) & mshr_dbf_home_fill_valid_sx1_q;
        end
    endgenerate

    generate
        for(entry=0;
                entry<`MSHR_ENTRIES_NUM;
                entry=entry+1) begin : txdat_mshr_clr_dbf_busy_entry_vec_sx3_comb_logic
            assign txdat_mshr_clr_dbf_busy_entry_vec_sx3[entry]
                   = (txdat_mshr_clr_dbf_busy_idx_sx3 == entry) & txdat_mshr_clr_dbf_busy_valid_sx3;
        end
    endgenerate

    //-----------------------------------------------------------------------------
    // DISPLAY FATAL
    //-----------------------------------------------------------------------------
`ifdef DISPLAY_FATAL
    `display_fatal_arm
    logic [`MSHR_ENTRIES_NUM-1:0] mshr_l3_pass_taken_sx_q;

    generate
        for(entry=0; entry<`MSHR_ENTRIES_NUM; entry=entry+1) begin : mshr_l3_pass_taken_logic
            always_ff @(posedge clk or posedge rst)begin
                if(rst == 1'b1)
                    mshr_l3_pass_taken_sx_q[entry] <= 1'b0;
                else if(mshr_req_set_s0[entry] == 1'b1)
                    mshr_l3_pass_taken_sx_q[entry] <= 1'b0;
                else if(mshr_l3_entry_vec_sx1[entry] == 1'b1)
                    mshr_l3_pass_taken_sx_q[entry] <= 1'b1;
            end

            // Table 4-16 (p.4-181) leaves the Requester Invalid after a WriteBackFull,
            // so the Home owes its Snoop Filter bit that clear -- only a pipeline pass
            // does it.
            `display_fatal_sva(!(mshr_can_retire_entry_sx1[entry] & mshr_wb_s1_q[entry]) ||
                               mshr_l3_pass_taken_sx_q[entry],
                               $sformatf("Fatal info: WriteBackFull retired with no cache-pipeline pass, so its Snoop Filter bit was never cleared: entry %0d", entry))

            // The back-invalidation broadcast is the one fan-out sized from the
            // coherent set rather than from the directory. An empty set is completed with no
            // snoop; one that took the snoop debt has a snoopee to reach getall on.
            `display_fatal_sva(!(mshr_snp_busy_set_sx[entry] & mshr_seq_s1_q[entry]) ||
                               (seq_snp_cnt != {`MSHR_SNPCNT_WIDTH{1'b0}}),
                               $sformatf("Fatal info: Snoop Filter back-invalidation took a snoop debt with an empty coherent set: entry %0d", entry))
        end
    endgenerate
`endif

    //-----------------------------------------------------------------------------
    // DISPLAY INFO
    //-----------------------------------------------------------------------------
`ifdef DISPLAY_INFO

    always_ff @(posedge clk)begin
        for (int i = 0;i<`MSHR_ENTRIES_NUM;i=i+1)begin
            if(mshr_entry_valid_sx_q[i])begin
                `display_info($sformatf("MSHR ENTRY %0h :\n sleep: %h\n need_to_wakeup_vec: %h\n l3_rd_busy: %h\n l3_rd_rdy: %h\n l3_fill_busy: %h\n l3_fill_rdy: %h\n mshr_snp_busy: %h\n mshr_txsnp_rdy: %h\n mshr_mem_rd_busy: %h\n mshr_mem_rd_rdy: %h\n mshr_mem_wr_busy: %h\n mshr_mem_wr_rdy: %h\n mshr_rn_data_busy: %h\n mshr_txdat_rn_rdy: %h\n mshr_sn_data_busy: %h\n mshr_txdat_sn_rdy: %h\n mshr_dbid_rdy: %h\n mshr_rd_receipt_rdy: %h\n mshr_comp_rdy: %h\n mshr_comp_busy: %h\n mshr_compack_busy: %h\n time:%0h\n",i,sleep_sx_q[i],need_to_wakeup_vec_sx_q[i],l3_rd_busy_s2_q[i],l3_rd_rdy_s2_q[i],l3_fill_busy_sx_q[i],l3_fill_rdy_s2_q[i],mshr_snp_busy_sx_q[i],mshr_txsnp_rdy_sx_q[i],mshr_mem_rd_busy_sx_q[i],mshr_mem_rd_rdy_sx_q[i],mshr_mem_wr_busy_sx_q[i],mshr_mem_wr_rdy_sx_q[i],mshr_rn_data_busy_sx_q[i],mshr_txdat_rn_rdy_sx_q[i],mshr_sn_data_busy_sx_q[i],mshr_txdat_sn_rdy_sx_q[i],mshr_dbid_rdy_s2_q[i],mshr_rd_receipt_rdy_s2_q[i],mshr_comp_rdy_s2_q[i],mshr_comp_busy_s2_q[i],mshr_compack_busy_sx_q[i],$time()));
            end
        end
    end
`endif
endmodule
