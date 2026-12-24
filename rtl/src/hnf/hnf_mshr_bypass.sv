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
*    Ziqing Li <liziqing@bosc.ac.cn>
*    Xiaotian Cao <caoxiaotian@bosc.ac.cn>
*    Chunyan Lin <linchunyan@bosc.ac.cn>
*/

`include "hnf_defines.svh"
`include "hnf_param.svh"

module hnf_mshr_bypass `HNF_PARAM
    (
    //global inputs
    input  wire                                clk,
    input  wire                                rst,

    //inputs from hnf_mshr_rxreq_parse
    input  wire                                li_mshr_rxreq_valid_s0,
    input  wire [3:0]                          li_mshr_rxreq_qos_s0,
    input  wire [chie_pkg::NID_WIDTH-1:0]      li_mshr_rxreq_srcid_s0,
    input  wire [11:0]                         li_mshr_rxreq_txnid_s0,
    input  chie_pkg::req_opcode_e              li_mshr_rxreq_opcode_s0,
    input  chie_pkg::size_e                    li_mshr_rxreq_size_s0,
    input  wire [chie_pkg::REQ_ADDR_WIDTH-1:0] li_mshr_rxreq_addr_s0,
    input  wire                                li_mshr_rxreq_ns_s0,
    input  chie_pkg::order_e                   li_mshr_rxreq_order_s0,
    input  wire [3:0]                          li_mshr_rxreq_pcrdtype_s0,
    input  chie_pkg::memattr_s                 li_mshr_rxreq_memattr_s0,
    input  wire [1:0]                          li_mshr_rxreq_tagop_s0,
    input  wire [7:0]                          li_mshr_rxreq_lpid_s0,
    input  wire                                li_mshr_rxreq_excl_s0,
    input  wire                                li_mshr_rxreq_expcompack_s0,
    // chie_pkg::write_zero() of the request as sent, alongside the
    // opcode this stage services it as (opennoc_hnf_pkg::hnf_serviced_as()).
    input  wire                                li_mshr_rxreq_wrzero_s0,
    input  wire                                li_mshr_rxreq_cw_merge_s0,
    input  wire                                li_mshr_rxreq_atm_fwd_s0,
    input  wire                                li_mshr_rxreq_l3_alloc_s0,
    // A stash write with a Stash target: its data passes through this Home, so no DWT.
    input  wire                                li_mshr_rxreq_stash_wr_tgt_s0,
    input  wire                                li_mshr_rxreq_tracetag_s0,
    input  chie_pkg::mpam_s                    li_mshr_rxreq_mpam_s0,
    input  chie_pkg::req_rsvdc_t               li_mshr_rxreq_rsvdc_s0,

    //inputs from hnf_mshr_qos
    input  wire [`MSHR_ENTRIES_WIDTH-1:0]      mshr_entry_idx_alloc_s1_q,
    input  wire                                mshr_alloc_en_s0,
    input  wire                                rxreq_cam_hazard_s1_q,
    input  wire                                mshr_dn_line_hold_s1,

    //inputs from hnf_mshr_global_monitor
    input  wire                                excl_pass_s1,
    input  wire                                excl_fail_s1,

    //inputs from hnf_link_txreq_wrap
    input  wire                                txreq_mshr_bypass_won_s1,

    //inputs from hnf_link_txrsp_wrap
    input  wire                                txrsp_mshr_bypass_won_s1,

    //outputs to hnf_link_txrsp_wrap
    output wire                                mshr_txrsp_bypass_valid_s1,
    output wire [3:0]                          mshr_txrsp_bypass_qos_s1,
    output wire [chie_pkg::NID_WIDTH-1:0]      mshr_txrsp_bypass_tgtid_s1,
    output wire [11:0]                         mshr_txrsp_bypass_txnid_s1,
    output chie_pkg::rsp_opcode_e              mshr_txrsp_bypass_opcode_s1,
    output chie_pkg::resp_err_e                mshr_txrsp_bypass_resperr_s1,
    output wire [11:0]                         mshr_txrsp_bypass_dbid_s1,
    output wire                                mshr_txrsp_bypass_tracetag_s1,

    //outputs to hnf_link_txreq_wrap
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

    //outputs to hnf_mshr_ctl
    output wire                                txreq_mshr_bypass_lost_s1,
    output wire                                txrsp_mshr_bypass_lost_s1
    );

    wire                                 req_rd_s0;
    wire                                 req_cb_s0;
    wire                                 req_wuf_s0;
    wire                                 req_wup_s0;
    wire                                 req_rdnosnp_s0;
    wire                                 req_wrnosnpful_s0;
    wire                                 req_wrnosnpptl_s0;
    wire                                 req_wrnosnp_s0;
    wire                                 req_ord_s0;
    wire                                 req_memattr_cacheable;

    logic [3:0]                          li_mshr_rxreq_qos_s1_q;
    logic [chie_pkg::NID_WIDTH-1:0]      li_mshr_rxreq_srcid_s1_q;
    logic [11:0]                         li_mshr_rxreq_txnid_s1_q;
    chie_pkg::req_opcode_e               li_mshr_rxreq_opcode_s1_q;
    chie_pkg::size_e                     li_mshr_rxreq_size_s1_q;
    logic [chie_pkg::REQ_ADDR_WIDTH-1:0] li_mshr_rxreq_addr_s1_q;
    chie_pkg::order_e                    li_mshr_rxreq_order_s1_q;
    logic                                li_mshr_rxreq_expcompack_s1_q;
    logic                                li_mshr_rxreq_ns_s1_q;
    logic [3:0]                          li_mshr_rxreq_pcrdtype_s1_q;
    chie_pkg::memattr_s                  li_mshr_rxreq_memattr_s1_q;
    logic                                li_mshr_rxreq_excl_s1_q;
    logic                                li_mshr_rxreq_tracetag_s1_q;
    logic [7:0]                          li_mshr_rxreq_lpid_s1_q;
    logic [1:0]                          li_mshr_rxreq_tagop_s1_q;
    chie_pkg::mpam_s                     li_mshr_rxreq_mpam_s1_q;
    chie_pkg::req_rsvdc_t                li_mshr_rxreq_rsvdc_s1_q;

    wire                                 rd_receipt_s0;
    wire                                 wr_compdbid_s0;
    wire                                 wr_dbid_s0;
    wire                                 tx_rdnosnp_s0;
    wire                                 tx_wrnosnpful_wuf_s0;

    logic                                rd_receipt_s1_q;
    logic                                wr_compdbid_s1_q;
    logic                                wr_dbid_s1_q;
    logic                                tx_rdnosnp_s1_q;
    logic                                tx_wrnosnpful_wuf_s1_q;
    wire                                 tx_wrnosnpful_s1;
    wire                                 tx_wrnosnpptl_s1;

    wire                                 dwt_eligible_s0;
    wire                                 do_dwt_wuf_s0;
    wire                                 do_dwt_wrnosnpfull_s0;
    wire                                 do_dwt_wrnosnpptl_s0;
    wire                                 do_dmt_s0;
    wire                                 do_sep_s0;
    logic                                do_sep_s1_q;
    logic                                do_dwt_wrnosnpfull_s1_q;
    logic                                do_dwt_wrnosnpptl_s1_q;
    logic                                do_dmt_s1_q;
    logic                                mshr_alloc_en_s1_q;

    assign req_rd_s0             = (li_mshr_rxreq_valid_s0)&&opennoc_hnf_pkg::hnf_receipt_read(li_mshr_rxreq_opcode_s0);
    // Table 4-16 (Sec 4.2.3 p.4-181)'s CopyBack set, which is what hnf_mshr_ctl's
    // op_wb/op_wc/op_we cover -- an opcode missing here never has its CompDBIDResp
    // released, because mshr_dbid_rdy_set_s2 hangs off txrsp_mshr_bypass_lost_s1.
    assign req_cb_s0             = (li_mshr_rxreq_valid_s0)&&(li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITEBACKFULL||li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITEEVICTFULL||li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITECLEANFULL||li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITEEVICTOREVICT);
    assign req_wuf_s0            = (li_mshr_rxreq_valid_s0)&&(li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITEUNIQUEFULL);
    assign req_wup_s0            = (li_mshr_rxreq_valid_s0)&&(li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITEUNIQUEPTL);
    assign req_rdnosnp_s0        = (li_mshr_rxreq_valid_s0)&&(li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_READNOSNP);
    assign req_wrnosnpful_s0     = (li_mshr_rxreq_valid_s0)&&(li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITENOSNPFULL);
    assign req_wrnosnpptl_s0     = (li_mshr_rxreq_valid_s0)&&(li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITENOSNPPTL);
    assign req_wrnosnp_s0        = (li_mshr_rxreq_valid_s0)&&(li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITENOSNPFULL||li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITENOSNPPTL);
    assign req_ord_s0            = (li_mshr_rxreq_valid_s0)&&opennoc_hnf_pkg::hnf_ordered(li_mshr_rxreq_order_s0);
    assign req_memattr_cacheable = li_mshr_rxreq_memattr_s0[2];



    always_ff @(posedge clk or posedge rst)begin :pass_qos
        if(rst)
            li_mshr_rxreq_qos_s1_q <= 'd0;
        else
            li_mshr_rxreq_qos_s1_q <= li_mshr_rxreq_qos_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_srcid
        if(rst)
            li_mshr_rxreq_srcid_s1_q <= 'd0;
        else
            li_mshr_rxreq_srcid_s1_q <= li_mshr_rxreq_srcid_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_txnid
        if(rst)
            li_mshr_rxreq_txnid_s1_q <= 'd0;
        else
            li_mshr_rxreq_txnid_s1_q <= li_mshr_rxreq_txnid_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_expcompack
        if(rst)
            li_mshr_rxreq_expcompack_s1_q <= 'd0;
        else
            li_mshr_rxreq_expcompack_s1_q <= li_mshr_rxreq_expcompack_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_opcode
        if(rst)
            li_mshr_rxreq_opcode_s1_q <= chie_pkg::REQ_REQLCRDRETURN;
        else
            li_mshr_rxreq_opcode_s1_q <= li_mshr_rxreq_opcode_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_excl
        if(rst)
            li_mshr_rxreq_excl_s1_q <= 'd0;
        else
            li_mshr_rxreq_excl_s1_q <= li_mshr_rxreq_excl_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_order
        if(rst)
            li_mshr_rxreq_order_s1_q <= chie_pkg::ORDER_NONE;
        else
            li_mshr_rxreq_order_s1_q <= li_mshr_rxreq_order_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_size
        if(rst)
            li_mshr_rxreq_size_s1_q  <= chie_pkg::SIZE_1B;
        else
            li_mshr_rxreq_size_s1_q  <= li_mshr_rxreq_size_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_tagop
        if(rst)
            li_mshr_rxreq_tagop_s1_q <= chie_pkg::TAGOP_INVALID;
        else
            li_mshr_rxreq_tagop_s1_q <= li_mshr_rxreq_tagop_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_addr
        if(rst)
            li_mshr_rxreq_addr_s1_q <= 'd0;
        else
            li_mshr_rxreq_addr_s1_q <= li_mshr_rxreq_addr_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_ns
        if(rst)
            li_mshr_rxreq_ns_s1_q <= 'd0;
        else
            li_mshr_rxreq_ns_s1_q <= li_mshr_rxreq_ns_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_pcrdtype
        if(rst)
            li_mshr_rxreq_pcrdtype_s1_q <= 'd0;
        else
            li_mshr_rxreq_pcrdtype_s1_q <= li_mshr_rxreq_pcrdtype_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_memattr
        if(rst)
            li_mshr_rxreq_memattr_s1_q <= 'd0;
        else
            li_mshr_rxreq_memattr_s1_q <= li_mshr_rxreq_memattr_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_tracetag
        if (rst)
            li_mshr_rxreq_tracetag_s1_q <= 'd0;
        else
            li_mshr_rxreq_tracetag_s1_q <= li_mshr_rxreq_tracetag_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_lpid
        if (rst)
            li_mshr_rxreq_lpid_s1_q <= 'd0;
        else
            li_mshr_rxreq_lpid_s1_q <= li_mshr_rxreq_lpid_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_mpam
        if (rst)
            li_mshr_rxreq_mpam_s1_q <= '0;
        else
            li_mshr_rxreq_mpam_s1_q <= li_mshr_rxreq_mpam_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_rsvdc
        if (rst)
            li_mshr_rxreq_rsvdc_s1_q <= '0;
        else
            li_mshr_rxreq_rsvdc_s1_q <= li_mshr_rxreq_rsvdc_s0;
    end


    //valid judgment
    // A read taking separate responses owes its RespSepData at acceptance, as an ordered one its ReadReceipt.
    assign rd_receipt_s0        = ((req_rd_s0&&req_ord_s0)||(req_rdnosnp_s0&&do_sep_s0))&&mshr_alloc_en_s0;
    assign wr_compdbid_s0       = (req_cb_s0||(req_wrnosnp_s0&&!li_mshr_rxreq_atm_fwd_s0&&(li_mshr_rxreq_excl_s0 == 1||(li_mshr_rxreq_order_s0 == 2'b10&&li_mshr_rxreq_expcompack_s0 == 1))))&&mshr_alloc_en_s0;
    // Table 4-39 (p.4-219) still gives a Write Zero a DBID -- "DBIDResp + Comp or
    // CompDBIDResp" -- even though its WriteData response is None. It cannot come
    // from the Subordinate the way a DWT write's does (Sec 4.2.3 p.4-176 forbids
    // DWT here), so this Home sources it, and Sec 2.5.9 (p.2-91) leaves its value
    // free: "not required to utilize the DBID field" in a Write Zero.
    // Under DWT the Subordinate grants the buffer instead (Table 13-21 p.13-430).
    // An Atomic passed on is granted here too: Table 4-22 (p.4-188) gives it DoDWT 0.
    assign wr_dbid_s0           = (li_mshr_rxreq_wrzero_s0||li_mshr_rxreq_atm_fwd_s0||req_wup_s0||(req_wuf_s0&&!do_dwt_wuf_s0))&&mshr_alloc_en_s0;
    assign tx_rdnosnp_s0        = req_rdnosnp_s0&&mshr_alloc_en_s0;
    // SS12.3 (p.12-374, MUST): a WriteUniqueFull that does not Update the tags of memory
    // that holds them (SS12.1 p.12-372) owes memory any Dirty ones, so hnf_mshr_ctl issues it.
    wire   wuf_no_tags_owed_s0  = (li_mshr_rxreq_tagop_s0 == chie_pkg::TAGOP_UPDATE) ||
                                  !opennoc_hnf_pkg::hnf_mte_mem(li_mshr_rxreq_memattr_s0);
    assign tx_wrnosnpful_wuf_s0 = req_wuf_s0&&!li_mshr_rxreq_l3_alloc_s0&&wuf_no_tags_owed_s0&&mshr_alloc_en_s0;

    assign tx_wrnosnpful_s1 = tx_wrnosnpful_wuf_s1_q||((li_mshr_rxreq_opcode_s1_q == chie_pkg::REQ_WRITENOSNPFULL)&&(excl_pass_s1 == 1||li_mshr_rxreq_excl_s1_q == 0)&&mshr_alloc_en_s1_q);
    assign tx_wrnosnpptl_s1 = ((li_mshr_rxreq_opcode_s1_q == chie_pkg::REQ_WRITENOSNPPTL)&&(excl_pass_s1 == 1||li_mshr_rxreq_excl_s1_q == 0)&&mshr_alloc_en_s1_q);

    always_ff @(posedge clk or posedge rst)begin :pass_alloc_en
        if (rst)
            mshr_alloc_en_s1_q <= 'd0;
        else
            mshr_alloc_en_s1_q <= mshr_alloc_en_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_rd_receipt
        if (rst)
            rd_receipt_s1_q <= 'd0;
        else
            rd_receipt_s1_q <= rd_receipt_s0;
    end

    always_ff @(posedge clk or posedge rst) begin:pass_wr_compdbid
        if (rst)
            wr_compdbid_s1_q <= 'd0;
        else
            wr_compdbid_s1_q <= wr_compdbid_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_wr_dbid
        if (rst)
            wr_dbid_s1_q <= 'd0;
        else
            wr_dbid_s1_q <= wr_dbid_s0;
    end

    always_ff @(posedge clk or posedge rst) begin:pass_tx_rdnosnp
        if (rst)
            tx_rdnosnp_s1_q <= 'd0;
        else
            tx_rdnosnp_s1_q <= tx_rdnosnp_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_tx_wrnosnpful_wuf
        if (rst)
            tx_wrnosnpful_wuf_s1_q <= 'd0;
        else
            tx_wrnosnpful_wuf_s1_q <= tx_wrnosnpful_wuf_s0;
    end

    // A Write Zero leaves as WriteNoSnpZero (Figure 2-17 p.2-79), a Combined Write as one
    // when it is passed on (SS16.2.2 p.16-475) and an Atomic as itself (SS16.3.2 p.16-479);
    // hnf_mshr_ctl forms all three, so none takes this path's plain WriteNoSnp.
    logic tx_wr_by_mshr_s1_q;
    always_ff @(posedge clk or posedge rst)begin :pass_tx_wr_by_mshr
        if (rst)
            tx_wr_by_mshr_s1_q <= 'd0;
        else
            tx_wr_by_mshr_s1_q <= li_mshr_rxreq_wrzero_s0 | li_mshr_rxreq_cw_merge_s0 | li_mshr_rxreq_atm_fwd_s0;
    end

    //dwt judgment
    // Sec 4.2.3 (p.4-176, MUST): DWT "is never permitted" for a Write Zero, whose
    // write data this Home sources itself and so has nothing to direct. Table 2-9
    // fn a (Sec 2.8 p.2-119) makes the Order/ExpCompAck pair Ordered Write
    // Observation, whose data this Home takes itself.
    assign dwt_eligible_s0      = (!li_mshr_rxreq_wrzero_s0) &&
           (!(li_mshr_rxreq_order_s0 == 2'b10 && li_mshr_rxreq_expcompack_s0==1));
    assign do_dwt_wuf_s0        = dwt_eligible_s0 && (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITEUNIQUEFULL) && (!li_mshr_rxreq_l3_alloc_s0) && (!li_mshr_rxreq_stash_wr_tgt_s0) &&
                                  wuf_no_tags_owed_s0;
    assign do_dwt_wrnosnpfull_s0 = do_dwt_wuf_s0 ||
           (dwt_eligible_s0 && (!li_mshr_rxreq_excl_s0) && (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITENOSNPFULL));

    assign do_dwt_wrnosnpptl_s0 = dwt_eligible_s0 && (!li_mshr_rxreq_excl_s0) && (li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_WRITENOSNPPTL);

    always_ff @(posedge clk or posedge rst)begin :pass_dwt_wrnosnpfull
        if (rst)
            do_dwt_wrnosnpfull_s1_q <= 'd0;
        else
            do_dwt_wrnosnpfull_s1_q <= do_dwt_wrnosnpfull_s0;
    end

    always_ff @(posedge clk or posedge rst)begin :pass_dwt_wrnosnpptl
        if (rst)
            do_dwt_wrnosnpptl_s1_q <= 'd0;
        else
            do_dwt_wrnosnpptl_s1_q <= do_dwt_wrnosnpptl_s0;
    end

    //dmt judgment
    assign do_dmt_s0 = opennoc_hnf_pkg::hnf_dmt_permitted(li_mshr_rxreq_order_s0, li_mshr_rxreq_expcompack_s0)&&(li_mshr_rxreq_excl_s0 == 0)&&(li_mshr_rxreq_opcode_s0 == chie_pkg::REQ_READNOSNP);
    always_ff @(posedge clk or posedge rst) begin: pass_do_dmt
        if (rst)
            do_dmt_s1_q <= 'd0;
        else
            do_dmt_s1_q <= do_dmt_s0;
    end

    // SS2.3.1 (p.2-46) flow 4: RespSepData from this Home and ReadNoSnpSep to the
    // Subordinate in place of DMT. Unordered reads only: SS5.1.9 (p.5-255) would hold
    // the next ordered request to the Subordinate until an ordered one's CompAck.
    assign do_sep_s0 = HNF_SEP_RESP_EN_PARAM && do_dmt_s0 && (li_mshr_rxreq_order_s0 == chie_pkg::ORDER_NONE) &&
                       (li_mshr_rxreq_tagop_s0 == chie_pkg::TAGOP_INVALID);
    always_ff @(posedge clk or posedge rst) begin: pass_do_sep
        if (rst)
            do_sep_s1_q <= 'd0;
        else
            do_sep_s1_q <= do_sep_s0;
    end

    //txrsp_bypass
    assign mshr_txrsp_bypass_valid_s1    = (rd_receipt_s1_q||wr_compdbid_s1_q||wr_dbid_s1_q)&&!rxreq_cam_hazard_s1_q;
    assign mshr_txrsp_bypass_qos_s1      = li_mshr_rxreq_qos_s1_q;
    assign mshr_txrsp_bypass_tgtid_s1    = li_mshr_rxreq_srcid_s1_q;
    assign mshr_txrsp_bypass_txnid_s1    = li_mshr_rxreq_txnid_s1_q;
    // Sec 2.8.5 (p.2-120): DBIDRespOrd also orders every later same-address request from
    // the source behind this one, which the address CAM's sleep chain already does for any
    // request, so an ordered write is granted with it.
    assign mshr_txrsp_bypass_opcode_s1   = rd_receipt_s1_q?(do_sep_s1_q?chie_pkg::RSP_RESPSEPDATA:chie_pkg::RSP_READRECEIPT):(wr_compdbid_s1_q?chie_pkg::RSP_COMPDBIDRESP:(wr_dbid_s1_q?(opennoc_hnf_pkg::hnf_ordered(li_mshr_rxreq_order_s1_q)?chie_pkg::RSP_DBIDRESPORD:chie_pkg::RSP_DBIDRESP):chie_pkg::RSP_RSPLCRDRETURN));
    assign mshr_txrsp_bypass_resperr_s1  = (wr_compdbid_s1_q&&li_mshr_rxreq_excl_s1_q&&excl_pass_s1)?chie_pkg::RESP_ERR_EX_OK:chie_pkg::RESP_ERR_NORM_OK;
    assign mshr_txrsp_bypass_dbid_s1     = {{(12-`MSHR_ENTRIES_WIDTH){1'b0}}, mshr_entry_idx_alloc_s1_q};
    assign mshr_txrsp_bypass_tracetag_s1 = li_mshr_rxreq_tracetag_s1_q;

    //txreq_bypass
    // Sec 4.11 (p.4-242, MUST): the arrival-time CAM stops guarding a line once an SLC
    // eviction rewrites the entry's address to the victim's, so the bypass asks the MSHR
    // whether this line's downstream access is still open rather than only that CAM.
    assign mshr_txreq_bypass_valid_s1       = (tx_rdnosnp_s1_q||((tx_wrnosnpful_s1||tx_wrnosnpptl_s1)&&!tx_wr_by_mshr_s1_q))&&!rxreq_cam_hazard_s1_q&&!mshr_dn_line_hold_s1&&!excl_fail_s1;
    assign mshr_txreq_bypass_qos_s1         = li_mshr_rxreq_qos_s1_q;
    assign mshr_txreq_bypass_txnid_s1       = {{(12-`MSHR_ENTRIES_WIDTH){1'b0}}, mshr_entry_idx_alloc_s1_q};
    // SS2.5.3 (p.2-88): a WriteNoSnp with TagOp Match names the Requester as ReturnNID
    // irrespective of DoDWT.
    wire   bypass_wr_match_s1               = !tx_rdnosnp_s1_q && (mshr_txreq_bypass_tagop_s1 == chie_pkg::TAGOP_MATCH);
    assign mshr_txreq_bypass_returnnid_s1   = (mshr_txreq_bypass_dodwt_s1||do_dmt_s1_q||bypass_wr_match_s1)?li_mshr_rxreq_srcid_s1_q:HNF_NID_PARAM[chie_pkg::NID_WIDTH-1:0];
    assign mshr_txreq_bypass_returntxnid_s1 = (mshr_txreq_bypass_dodwt_s1||do_dmt_s1_q||bypass_wr_match_s1)?li_mshr_rxreq_txnid_s1_q:{{(12-`MSHR_ENTRIES_WIDTH){1'b0}}, mshr_entry_idx_alloc_s1_q};
    // SS12.10 (p.12-385, MUST): a Match's TagGroupID "must be returned in the TagMatch".
    assign mshr_txreq_bypass_taggroupid_s1  = bypass_wr_match_s1 ? li_mshr_rxreq_lpid_s1_q : 8'd0;
    // SS12.10 (p.12-385): the request issued for the Requester carries its TagOp.
    assign mshr_txreq_bypass_tagop_s1       = !tx_rdnosnp_s1_q
                                            ? opennoc_hnf_pkg::hnf_dn_wr_tagop(li_mshr_rxreq_tagop_s1_q, tx_wrnosnpful_s1, li_mshr_rxreq_memattr_s1_q)
                                            : (li_mshr_rxreq_tagop_s1_q inside {chie_pkg::TAGOP_TRANSFER, chie_pkg::TAGOP_MATCH})
                                            ? opennoc_hnf_pkg::hnf_dn_rd_tagop(li_mshr_rxreq_tagop_s1_q, do_dmt_s1_q,
                                                                               li_mshr_rxreq_size_s1_q, li_mshr_rxreq_memattr_s1_q)
                                            : chie_pkg::TAGOP_INVALID;
    assign mshr_txreq_bypass_opcode_s1      = tx_rdnosnp_s1_q?(do_sep_s1_q?chie_pkg::REQ_READNOSNPSEP:chie_pkg::REQ_READNOSNP):(tx_wrnosnpful_s1?chie_pkg::REQ_WRITENOSNPFULL:(tx_wrnosnpptl_s1?chie_pkg::REQ_WRITENOSNPPTL:chie_pkg::REQ_REQLCRDRETURN));
    assign mshr_txreq_bypass_size_s1        = li_mshr_rxreq_size_s1_q;
    assign mshr_txreq_bypass_addr_s1        = li_mshr_rxreq_addr_s1_q;
    assign mshr_txreq_bypass_ns_s1          = li_mshr_rxreq_ns_s1_q;
    assign mshr_txreq_bypass_allowretry_s1  = 1'b1;
    // Table 2-6 (SS2.3.1 p.2-48): a DMT read without CompAck obtains Request Accepted from
    // the SN; a ReadNoSnpSep always does, as the CompAck may precede the SN's acceptance.
    assign mshr_txreq_bypass_order_s1       = (tx_rdnosnp_s1_q&&do_dmt_s1_q&&(do_sep_s1_q||(li_mshr_rxreq_expcompack_s1_q == 0))) ? chie_pkg::ORDER_RSVD : chie_pkg::ORDER_NONE;
    assign mshr_txreq_bypass_pcrdtype_s1    = li_mshr_rxreq_pcrdtype_s1_q;
    assign mshr_txreq_bypass_memattr_s1     = li_mshr_rxreq_memattr_s1_q;
    assign mshr_txreq_bypass_dodwt_s1       = tx_rdnosnp_s1_q?1'd0:(tx_wrnosnpful_s1?do_dwt_wrnosnpfull_s1_q:(tx_wrnosnpptl_s1?do_dwt_wrnosnpptl_s1_q:1'd0));
    assign mshr_txreq_bypass_tracetag_s1    = li_mshr_rxreq_tracetag_s1_q;
    assign mshr_txreq_bypass_mpam_s1        = li_mshr_rxreq_mpam_s1_q;
    assign mshr_txreq_bypass_rsvdc_s1       = li_mshr_rxreq_rsvdc_s1_q;

    //bypass_lost
    assign txreq_mshr_bypass_lost_s1 = (mshr_txreq_bypass_valid_s1&&!txreq_mshr_bypass_won_s1)||((rxreq_cam_hazard_s1_q||mshr_dn_line_hold_s1)&&(tx_rdnosnp_s1_q||tx_wrnosnpful_s1||tx_wrnosnpptl_s1))||
                                       (tx_wr_by_mshr_s1_q&&(tx_wrnosnpful_s1||tx_wrnosnpptl_s1));
    assign txrsp_mshr_bypass_lost_s1 = (mshr_txrsp_bypass_valid_s1&&!txrsp_mshr_bypass_won_s1)||(rxreq_cam_hazard_s1_q&&(rd_receipt_s1_q||wr_compdbid_s1_q||wr_dbid_s1_q));

endmodule
