/*
 * Copyright 2026 circuitli (https://github.com)
 *
 * Licensed under the CERN Open Hardware Licence Version 2 - Weakly Reciprocal (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     https://cern-ohl.web.cern.ch/
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */
 
 ifndef OAI211_1_V
`define OAI211_1_V
`default_nettype none

module oai211_1 (
    input  wire A1,
    input  wire A2,
    input  wire B1,
    input  wire C1,
    output wire Y
);

`ifdef IHP_SG13G2
    // IHP SG13G2 Open-Source 130nm OAI211 Compound Cell Implementation
    // Y = !((A1 | A2) & B1 & C1)
    wire or_net;
    wire and_ab_net;
    wire and_abc_net;

    // 1. (A1 | A2)
    sg13g2_or2_1 u_ihp_or (
        .A(A1),
        .B(A2),
        .X(or_net)
    );

    // 2. (A1 | A2) & B1
    sg13g2_and2_1 u_ihp_and_ab (
        .A(or_net),
        .B(B1),
        .X(and_ab_net)
    );

    // 3. (A1 | A2) & B1 & C1
    sg13g2_and2_1 u_ihp_and_abc (
        .A(and_ab_net),
        .B(C1),
        .X(and_abc_net)
    );

    // 4. Invert
    sg13g2_inv_1 u_ihp_output_inv (
        .A(and_abc_net),
        .Y(Y)
    );

`elsif IHP_SG13CMOS5L
    wire or_net;
    wire and_ab_net;
    wire and_abc_net;

    sg13cmos5l_or2_1 u_ihp_or (
        .A(A1),
        .B(A2),
        .X(or_net)
    );

    sg13cmos5l_and2_1 u_ihp_and_ab (
        .A(or_net),
        .B(B1),
        .X(and_ab_net)
    );

    sg13cmos5l_and2_1 u_ihp_and_abc (
        .A(and_ab_net),
        .B(C1),
        .X(and_abc_net)
    );

    sg13cmos5l_inv_1 u_ihp_output_inv (
        .A(and_abc_net),
        .Y(Y)
    );

`elsif SKY130
    // SkyWater Sky130 Native High-Density OAI211 Cell Footprint
    sky130_fd_sc_hd__oai211_1 u_sky_oai (
        .A1(A1),
        .A2(A2),
        .B1(B1),
        .C1(C1),
        .Y(Y)
    );

`elsif GF180MCU
    // GlobalFoundries Native 7-track 5V OAI211 Footprint
    gf180mcu_fd_sc_mcu7t5v0__oai211_1 u_gf_oai (
        .A1(A1),
        .A2(A2),
        .B(B1),
        .C(C1),
        .ZN(Y)
    );

`else
    // Pure behavioral fallback for local verification (Verilator / SBY)
    assign Y = !((A1 || A2) && B1 && C1);
`endif

endmodule

`default_nettype wire
`endif
