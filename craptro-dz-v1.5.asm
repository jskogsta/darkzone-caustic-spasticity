/* +-------------------------------------------------------------------+
    DarkZone demo for Syntax party in Melbourne Australia November 2019
	Code: Agnostic
    Logo: Intrinsic
   +-------------------------------------------------------------------+ */

#import "macros/macros.asm"

//.var bitmap_colors = LoadBinary("bitmaps/dzlogo_screen.raw")
//.var bitmap_bitmap = LoadBinary("bitmaps/dzlogo_bitmap.raw")
.var bitmap_colors = LoadBinary("bitmaps/dzlogo_320x200_2_high_screen.raw")
.var bitmap_bitmap = LoadBinary("bitmaps/dzlogo_320x200_2_high_bitmap.raw")
.var part_1_music = LoadSid("resources/Active_Intro_14.sid")

.var vic_bank_2=2 							// vic bank 2 = 32768 ($8000-$BFFF)
.var vic_base_2=$4000*vic_bank_2    			// a VIC-II bank indicates a 16K region
.var screen_memory_2=$0c00 + vic_base_2			// screen memory = 3072 + 32768 = 35840 (0x8c00)
.var bitmap_address_2=$2000 + vic_base_2 		// bitmap address = 40960 (0xa000)
.var text_mode_screen_memory_2=vic_base_2		// text memory = $8000. Charset in $1000 which is in bank 2 mapped to character rom

.var vic_bank_3=3
.var vic_base_3=$4000*vic_bank_3
.var screen_memory_3=$0c00 + vic_base_3
.var bitmap_address_3=$2000 + vic_base_3
.var text_mode_screen_memory_3=vic_base_3

// The bitmap pointer has to reside in zero page because of the indirect addressing mode used. Screen buffer #1.
.const bitmap_pointer = $32
.const screen_color_pointer = $34

// IRQ Interupt setup
//.const part_1_irq0line = 16
//.const part_1_textmodeswitchline = 17
//.const part_1_rastercolorline = 18
.const part_2_irq0line = 16
.const part_2_textmodeswitchline = 225
.const part_2_rastercolorline = 250

// Screen & border registers
.label border_color = $d020
.label screen_color = $d021

// ZERO PAGE VARIABLES : Used for line drawing routine, which is placed in zp
.const r0=$02
.const r1=$04
.const r2=$06
.const r3=$08
.const r4=$0a 	// 10
.const r5=$0c 	// 12
.const r6=$0e 	// 14
.const r7=$10 	// 16
.const r8=$12 	// 18 
.const r9=$14

// -----------------------------------------------------------------------------------------------------------------------------
// ZERO PAGE VARIABLES : Vector Routine : Pointer to vector object line data
// -----------------------------------------------------------------------------------------------------------------------------
.const v1=$16
.const v2=$17
.const v_x1_lo=$18
.const v_x1_hi=$19
.const v_x2_lo=$1a
.const v_x2_hi=$1b
.const v_y1_lo=$1c
.const v_y1_hi=$1d
.const v_y2_lo=$1e
.const v_y2_hi=$1f

// -----------------------------------------------------------------------------------------------------------------------------
// ZERO PAGE VARIABLES : Vector Routine : Pointer to vector objects pointer list that point to the rotated polar coordinates
//
// vector_font_rot__vex_lo:
// vector_font_rot__vex_hi:
// vector_font_rot_vexx_lo:
// vector_font_rot_vexx_hi:
// vector_font_rot__vey_lo:
// vector_font_rot__vey_hi:
// vector_font_rot_vey2_lo:
// vector_font_rot_vey2_hi:
//
// -----------------------------------------------------------------------------------------------------------------------------

.const v_L__vex_lo=$20
.const v_L__vex_hi=$21
.const v_L_vexx_lo=$22
.const v_L_vexx_hi=$23
.const v_L__vey_lo=$24
.const v_L__vey_hi=$25
.const v_L_vey2_lo=$26
.const v_L_vey2_hi=$27

// -----------------------------------------------------------------------------------------------------------------------------
// ZERO PAGE VARIABLES : Vector Routine : Pointer to vector objects pointer list that point to the projected screen coordinates
//
// vector_font_prj__vex_lo:
// vector_font_prj__vex_hi:
// vector_font_prj_vexx_lo:
// vector_font_prj_vexx_hi:
// vector_font_prj__vey_lo:
// vector_font_prj__vey_hi:
// vector_font_prj_vey2_lo:
// vector_font_prj_vey2_hi:
//
// -----------------------------------------------------------------------------------------------------------------------------

.const v_P__vex_lo=$28
.const v_P__vex_hi=$29
.const v_P_vexx_lo=$2a
.const v_P_vexx_hi=$2b
.const v_P__vey_lo=$2c
.const v_P__vey_hi=$2d
.const v_P_vey2_lo=$2e
.const v_P_vey2_hi=$2f

// ZERO PAGE VARIABLE : These are the pointers to the scroll text, which can be >256 characters. hence the lo/hi reference
.const charpos_temp_lo = $30
.const charpos_temp_hi = $31

// ZERO PAGE VARIABLE : These are pointers used for the 
.const ScreenBuffer2_part1_lo=$32
.const ScreenBuffer2_part1_hi=$33
.const ScreenBuffer2_part2_lo=$34
.const ScreenBuffer2_part2_hi=$35

.const BitmapBuffer2_part1_lo=$36
.const BitmapBuffer2_part1_hi=$37
.const BitmapBuffer2_part2_lo=$38
.const BitmapBuffer2_part2_hi=$39

.const ScreenColorBuffer2_part1_lo=$4a
.const ScreenColorBuffer2_part1_hi=$4b
.const ScreenColorBuffer2_part2_lo=$4c
.const ScreenColorBuffer2_part2_hi=$4d
.const BitmapColorBuffer2_part1_lo=$4e
.const BitmapColorBuffer2_part1_hi=$4f
.const BitmapColorBuffer2_part2_lo=$50
.const BitmapColorBuffer2_part2_hi=$51

// Gradually display logo routine - ZP pointers used to gradually display the logo in screen buffer
.const Copy_Logo_Y_Lo=$52
.const Copy_Logo_Y_Hi=$53
.const Copy_Logo_X_Lo=$54
.const Copy_Logo_X_Hi=$55

.const Copy_Bitmap_Y_Lo=$56
.const Copy_Bitmap_Y_Hi=$57
.const Copy_Bitmap_X_Lo=$58
.const Copy_Bitmap_X_Hi=$59

.const Copy_Logo_Colors_Y_Lo=$6a
.const Copy_Logo_Colors_Y_Hi=$6b
.const Copy_Logo_Colors_X_Lo=$6c
.const Copy_Logo_Colors_X_Hi=$6d

.const Copy_Bitmap_Colors_Y_Lo=$6e
.const Copy_Bitmap_Colors_Y_Hi=$6f
.const Copy_Bitmap_Colors_X_Lo=$70
.const Copy_Bitmap_Colors_X_Hi=$71

// zp used for the plotPoint sub routine
.const dest_lo=$72
.const dest_hi=$73


// Line drawing routine
// sub routines later use coordinate names even though they reference the zero page registers
.const x1 = r0
.const y1 = r1
.const x2 = r2
.const y2 = r3
// sub routines later use these descriptive names even though they reference the zero page registers
.const dx = r4 			// delta x
.const dy = r5 			// delta y
.const xi = r5+1 		// l/r flag
.const yi = r6 			// u/d flag
.const base = r7 		// base of pixel addr
.const m = r6+1 		// pixel mask
.const c = r8 			// count
.const r = r9

.const xc = r0
.const yc = r1
.const ptemp = r6+1



// [Line drawing data] -----------------------------------------------------------------------

BasicUpstart2(start)

start:    
	jsr init_data_variables

//	// bits 0-2 > %x10: RAM visible at $A000-$BFFF; KERNAL ROM visible at $E000-$FFFF.
//	// http://www.awsm.de/mem64/?fbclid=IwAR1NmZ-i-bOoJlYiyXTxPtGVpGYF_eAXo8Ksr7xVamqgvSNsE1xtNyeskr8
//	lda #%00110110
//	sta $01

	// init music
	lda #part_1_music.startSong-1
	jsr part_1_music.init

	// Clear out the screen buffers to black as we are going to switch to them going into part #2
	// Just making sure they are black and as such don't get any flickering when we switch to gfx mode
	FillBitmap(bitmap_address_2, $00)
	FillScreenMemory(screen_memory_2, $00)
	FillBitmap(bitmap_address_3, $00)
	FillScreenMemory(screen_memory_3, $00)

main_loop:
	lda #%00000001
	eor active_demo_part
	and #%00000001
	beq demo_part_1
	jmp check_demo_part_2
demo_part_1:
	// Demo part #1 - code here
	jsr demo_section_part_8
	jmp check_demo_part_end

check_demo_part_2:
	lda #%00000010
	eor active_demo_part
	and #%00000010
	beq demo_part_2
	jmp check_demo_part_3
demo_part_2:
	// Demo part #2 - code here
	// we need to put in a delay here, or else it will transition in too fast.. 
	jsr time_delay_1
	jsr time_delay_1
	jsr time_delay_1
	jsr demo_section_part_2
	jmp check_demo_part_end

check_demo_part_3:
	lda #%00000100
	eor active_demo_part
	and #%00000100
	beq demo_part_3
	jmp check_demo_part_4
demo_part_3:
	// Demo part #3 - code here
	// we need to put in a delay here, or else it will transition in too fast.. 
	jsr time_delay_1
	jsr time_delay_1
	jsr time_delay_1
	jsr demo_section_part_3
	jmp check_demo_part_end

check_demo_part_4:
	lda #%00001000
	eor active_demo_part
	and #%00001000
	beq demo_part_4
	jmp check_demo_part_5
demo_part_4:
	// Demo part #4 - code here
	// we need to put in a delay here, or else it will transition in too fast.. 
	jsr time_delay_1
	jsr time_delay_1
	jsr time_delay_1
	jsr demo_section_part_4
	jmp check_demo_part_end

check_demo_part_5:
	lda #%00010000
	eor active_demo_part
	and #%00010000
	beq demo_part_5
	jmp check_demo_part_6
demo_part_5:
	// Demo part #5 - code here
	jsr time_delay_1
	jsr time_delay_1
	jsr time_delay_1
	jsr demo_section_part_5
	jmp check_demo_part_end

check_demo_part_6:
	lda #%00100000
	eor active_demo_part
	and #%00100000
	beq demo_part_6
	jmp check_demo_part_7
demo_part_6:
	// Demo part #6 - code here
	jsr demo_section_part_6
	jmp check_demo_part_end


check_demo_part_7:
	lda #%01000000
	eor active_demo_part
	and #%01000000
	beq demo_part_7
	jmp check_demo_part_8
demo_part_7:
	// Demo part #7 - code here
	jsr demo_section_part_7
	jmp check_demo_part_end


check_demo_part_8:
	lda #%10000000
	eor active_demo_part
	and #%10000000
	beq demo_part_8
	jmp check_demo_part_end
demo_part_8:
	// Demo part #8 - code here
//	jsr demo_section_part_8
	jmp check_demo_part_end

check_demo_part_end:

	jmp main_loop



// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=
//  DATA
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=

// -------------------------------------------------
// Ghostbyte persistence in demo part 1
// -------------------------------------------------
ghostbyte_demo_section_part_1: 	.byte 0 	// persisting ghostbyte in standard video buffer as it does not turn background "black" by default

// -------------------------------------------------
// Double screen buffer flag
// -------------------------------------------------
switch_flag: 	.byte 1 		// starts from 2   

// -------------------------------------------------
// Demo part
// -------------------------------------------------
active_demo_part: 		.byte 0 	// This is a variable that counts up from 0 the parts in the demo. 

// -------------------------------------------------
// Text based scroller data
// -------------------------------------------------
framecount: 	.byte 0
charpos:    	.byte 0, 0
scrolltext: 
    .text "darkzone vectro at syntax 2019. code: agnostic gfx: intrinsic "
    .text "sid: unknown url: www.darkzone.no                             "
scrolltextend:


// -------------------------------------------------
// SID tune
// -------------------------------------------------
*=part_1_music.location "SID Music - Part 1"
	.fill part_1_music.size, part_1_music.getData(i)


// -------------------------------------------------
// Sections on / off data
// -------------------------------------------------

logo_float: 	.byte 0 		// 0 if logo float is off, 1 is logo float is on

// -------------------------------------------------
// Line drawing & pixel update routines
// -------------------------------------------------

// pixel masks used by the line drawing & pixel update routines
bitab: 	.byte 128,64,32,16,8,4,2,1

lotab:
hitab: .fill 25*2, mod(i,2) == 0 ? <(bitmap_address_2+floor(i/2)*$140): >(bitmap_address_2+floor(i/2)*$140)

lotab2:
hitab2: .fill 25*2, mod(i,2) == 0 ? <(bitmap_address_3+floor(i/2)*$140): >(bitmap_address_3+floor(i/2)*$140)

// screen memory look up table for the line drawing & pixel update routines. This is replaced by the table generations above.. 
//
//lotab:	//lotab =* ; base addresses
//hitab:	//hitab =*+1 ; in kick assembler you can solve this by adding a byte reference in the lda command itself: lda hitab+1,x
//
//	.word $a000,$a140,$a280,$a3c0
//	.word $a500,$a640,$a780,$a8c0
//	.word $aa00,$ab40,$ac80,$adc0
//	.word $af00,$b040,$b180,$b2c0
//	.word $b400,$b540,$b680,$b7c0
//	.word $b900,$ba40,$bb80,$bcc0
//	.word $be00

// -------------------------------------------------
// Bitmap cell fill/clear routines
// -------------------------------------------------

// bitmap cell fill/clear data used by the cell based bitmap routines - screen buffer 1
Y_Table_Lo: .fill 25,<(bitmap_address_2+i*320)
Y_Table_Hi: .fill 25,>(bitmap_address_2+i*320)
X_Table_Lo: .fill 40,<(i*8)
X_Table_Hi: .fill 40,>(i*8)
Y_Color_Table_Lo: .fill 25,<(screen_memory_2+i*40)
Y_Color_Table_Hi: .fill 25,>(screen_memory_2+i*40)
X_Color_Table_Lo: .fill 40,<(i)
X_Color_Table_Hi: .fill 40,>(i)
XY_block_row_height:	.byte 0
XY_block_row_width:		.byte 0
XY_block_start_row:		.byte 0
X1_block:				.byte 0
Y1_block:				.byte 0
X2_block:				.byte 0
Y2_block:				.byte 0
XY_block_temporary_1:	.byte 0
XY_block_temporary_2:	.byte 0
XY_block_temporary_3:	.byte 0
XY_block_temporary_4:	.byte 0


// -------------------------------------------------
// Vector based routines including line clipping
// -------------------------------------------------

// Vector routine - storage locations for draw object routine
rx:				.byte 0
cube_c:			.byte 0
cube_s:			.byte 0
temp_y:			.byte 0
temp_z:			.byte 0
temp_x: 		.byte 0
prod:			.byte 0,0
point_index:	.byte 0
draw_count:		.byte 0
n_flag_divs:	.byte 0
//actual_screen: 	.byte 0,0,0,0

vexy_counter:	.byte 0
vex:			.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 		// x lo byte
vexx:			.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0		// x hi byte
vey:			.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0		// y lo byte
vey2:			.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0		// y hi byte

// These polar coordinates cause 8 bit overflow in rotation / projection routines 
//x_component:	.byte -43, 44, 30, 70, 80, 12, 23,-28,-70, 18,  1, -7, -2, -1,  3,-80
//y_component: 	.byte -44,-44, -7, -7, 28, 28,-12,-12, -6, -6, 46, 32, 32, 36, 28, 28
//z_component: 	.byte   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0
// This is a scaled down version of the object
//x_component:	.byte -43, 44, 30, 50, 60, 12, 23,-28,-50, 18,  1, -7, -2, -1,  3,-60
//y_component: 	.byte -44,-44, -7, -7, 28, 28,-12,-12, -6, -6, 46, 32, 32, 36, 28, 28
//z_component: 	.byte   0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0,  0

// working coordinates
xd_component:	.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
yd_component:	.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
zd_component:	.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

dzlogodataxyincrement: 		.byte 0


// -------------------------------------------------
// Vector text: DARKZONE
// -------------------------------------------------
// This data table holds the address reference to the character vector coordinates
// This section of the data is a pointer to the number of points that the object has and the individual polar coordinates that it has
vector_font_x_lo: 		.byte <vector_font_D__x,<vector_font_A__x,<vector_font_R__x,<vector_font_K__x,<vector_font_Z__x,<vector_font_O__x,<vector_font_N__x,<vector_font_E__x
vector_font_x_hi:		.byte >vector_font_D__x,>vector_font_A__x,>vector_font_R__x,>vector_font_K__x,>vector_font_Z__x,>vector_font_O__x,>vector_font_N__x,>vector_font_E__x
vector_font_y_lo:		.byte <vector_font_D__y,<vector_font_A__y,<vector_font_R__y,<vector_font_K__y,<vector_font_Z__y,<vector_font_O__y,<vector_font_N__y,<vector_font_E__y
vector_font_y_hi:		.byte >vector_font_D__y,>vector_font_A__y,>vector_font_R__y,>vector_font_K__y,>vector_font_Z__y,>vector_font_O__y,>vector_font_N__y,>vector_font_E__y
vector_font_z_lo:		.byte <vector_font_D__z,<vector_font_A__z,<vector_font_R__z,<vector_font_K__z,<vector_font_Z__z,<vector_font_O__z,<vector_font_N__z,<vector_font_E__z
vector_font_z_hi:		.byte >vector_font_D__z,>vector_font_A__z,>vector_font_R__z,>vector_font_K__z,>vector_font_Z__z,>vector_font_O__z,>vector_font_N__z,>vector_font_E__z
vector_font_n_lo:		.byte <vector_font_D__n,<vector_font_A__n,<vector_font_R__n,<vector_font_K__n,<vector_font_Z__n,<vector_font_O__n,<vector_font_N__n,<vector_font_E__n
vector_font_n_hi:		.byte >vector_font_D__n,>vector_font_A__n,>vector_font_R__n,>vector_font_K__n,>vector_font_Z__n,>vector_font_O__n,>vector_font_N__n,>vector_font_E__n
// This section of the data is a pointer to the object's line segments. E.g the number and structure of the object's lines that has to be drawn
vector_font_l_lo: 		.byte <vector_font_D__l,<vector_font_A__l,<vector_font_R__l,<vector_font_K__l,<vector_font_Z__l,<vector_font_O__l,<vector_font_N__l,<vector_font_E__l
vector_font_l_hi: 		.byte >vector_font_D__l,>vector_font_A__l,>vector_font_R__l,>vector_font_K__l,>vector_font_Z__l,>vector_font_O__l,>vector_font_N__l,>vector_font_E__l
vector_font_x1_lo: 		.byte <vector_font_D_x1,<vector_font_A_x1,<vector_font_R_x1,<vector_font_K_x1,<vector_font_Z_x1,<vector_font_O_x1,<vector_font_N_x1,<vector_font_E_x1
vector_font_x1_hi: 		.byte >vector_font_D_x1,>vector_font_A_x1,>vector_font_R_x1,>vector_font_K_x1,>vector_font_Z_x1,>vector_font_O_x1,>vector_font_N_x1,>vector_font_E_x1
vector_font_x2_lo: 		.byte <vector_font_D_x2,<vector_font_A_x2,<vector_font_R_x2,<vector_font_K_x2,<vector_font_Z_x2,<vector_font_O_x2,<vector_font_N_x2,<vector_font_E_x2
vector_font_x2_hi: 		.byte >vector_font_D_x2,>vector_font_A_x2,>vector_font_R_x2,>vector_font_K_x2,>vector_font_Z_x2,>vector_font_O_x2,>vector_font_N_x2,>vector_font_E_x2
vector_font_y1_lo:		.byte <vector_font_D_y1,<vector_font_A_y1,<vector_font_R_y1,<vector_font_K_y1,<vector_font_Z_y1,<vector_font_O_y1,<vector_font_N_y1,<vector_font_E_y1
vector_font_y1_hi:		.byte >vector_font_D_y1,>vector_font_A_y1,>vector_font_R_y1,>vector_font_K_y1,>vector_font_Z_y1,>vector_font_O_y1,>vector_font_N_y1,>vector_font_E_y1
vector_font_y2_lo: 		.byte <vector_font_D_y2,<vector_font_A_y2,<vector_font_R_y2,<vector_font_K_y2,<vector_font_Z_y2,<vector_font_O_y2,<vector_font_N_y2,<vector_font_E_y2
vector_font_y2_hi: 		.byte >vector_font_D_y2,>vector_font_A_y2,>vector_font_R_y2,>vector_font_K_y2,>vector_font_Z_y2,>vector_font_O_y2,>vector_font_N_y2,>vector_font_E_y2
// This seciton of the data is a pointer to the object's rotated polar coordinates. This will be updated by the main rotation routine and stored in the objects data structure
vector_font_rot__vex_lo:	.byte <vector_font_D_R__vex,<vector_font_A_R__vex,<vector_font_R_R__vex,<vector_font_K_R__vex,<vector_font_Z_R__vex,<vector_font_O_R__vex,<vector_font_N_R__vex,<vector_font_E_R__vex
vector_font_rot__vex_hi:	.byte >vector_font_D_R__vex,>vector_font_A_R__vex,>vector_font_R_R__vex,>vector_font_K_R__vex,>vector_font_Z_R__vex,>vector_font_O_R__vex,>vector_font_N_R__vex,>vector_font_E_R__vex
vector_font_rot_vexx_lo:	.byte <vector_font_D_R_vexx,<vector_font_A_R_vexx,<vector_font_R_R_vexx,<vector_font_K_R_vexx,<vector_font_Z_R_vexx,<vector_font_O_R_vexx,<vector_font_N_R_vexx,<vector_font_E_R_vexx
vector_font_rot_vexx_hi:	.byte >vector_font_D_R_vexx,>vector_font_A_R_vexx,>vector_font_R_R_vexx,>vector_font_K_R_vexx,>vector_font_Z_R_vexx,>vector_font_O_R_vexx,>vector_font_N_R_vexx,>vector_font_E_R_vexx
vector_font_rot__vey_lo:	.byte <vector_font_D_R__vey,<vector_font_A_R__vey,<vector_font_R_R__vey,<vector_font_K_R__vey,<vector_font_Z_R__vey,<vector_font_O_R__vey,<vector_font_N_R__vey,<vector_font_E_R__vey
vector_font_rot__vey_hi:	.byte >vector_font_D_R__vey,>vector_font_A_R__vey,>vector_font_R_R__vey,>vector_font_K_R__vey,>vector_font_Z_R__vey,>vector_font_O_R__vey,>vector_font_N_R__vey,>vector_font_E_R__vey
vector_font_rot_vey2_lo:	.byte <vector_font_D_R_vey2,<vector_font_A_R_vey2,<vector_font_R_R_vey2,<vector_font_K_R_vey2,<vector_font_Z_R_vey2,<vector_font_O_R_vey2,<vector_font_N_R_vey2,<vector_font_E_R_vey2
vector_font_rot_vey2_hi:	.byte >vector_font_D_R_vey2,>vector_font_A_R_vey2,>vector_font_R_R_vey2,>vector_font_K_R_vey2,>vector_font_Z_R_vey2,>vector_font_O_R_vey2,>vector_font_N_R_vey2,>vector_font_E_R_vey2
// This seciton of the data is a pointer to the object's projected coordinates. This will be updated by the update coordinates routine, which will then store the projected coordinates in the objects data structure
vector_font_prj__vex_lo:	.byte <vector_font_D_P__vex,<vector_font_A_P__vex,<vector_font_R_P__vex,<vector_font_K_P__vex,<vector_font_Z_P__vex,<vector_font_O_P__vex,<vector_font_N_P__vex,<vector_font_E_P__vex
vector_font_prj__vex_hi:	.byte >vector_font_D_P__vex,>vector_font_A_P__vex,>vector_font_R_P__vex,>vector_font_K_P__vex,>vector_font_Z_P__vex,>vector_font_O_P__vex,>vector_font_N_P__vex,>vector_font_E_P__vex
vector_font_prj_vexx_lo:	.byte <vector_font_D_P_vexx,<vector_font_A_P_vexx,<vector_font_R_P_vexx,<vector_font_K_P_vexx,<vector_font_Z_P_vexx,<vector_font_O_P_vexx,<vector_font_N_P_vexx,<vector_font_E_P_vexx
vector_font_prj_vexx_hi:	.byte >vector_font_D_P_vexx,>vector_font_A_P_vexx,>vector_font_R_P_vexx,>vector_font_K_P_vexx,>vector_font_Z_P_vexx,>vector_font_O_P_vexx,>vector_font_N_P_vexx,>vector_font_E_P_vexx
vector_font_prj__vey_lo:	.byte <vector_font_D_P__vey,<vector_font_A_P__vey,<vector_font_R_P__vey,<vector_font_K_P__vey,<vector_font_Z_P__vey,<vector_font_O_P__vey,<vector_font_N_P__vey,<vector_font_E_P__vey
vector_font_prj__vey_hi:	.byte >vector_font_D_P__vey,>vector_font_A_P__vey,>vector_font_R_P__vey,>vector_font_K_P__vey,>vector_font_Z_P__vey,>vector_font_O_P__vey,>vector_font_N_P__vey,>vector_font_E_P__vey
vector_font_prj_vey2_lo:	.byte <vector_font_D_P_vey2,<vector_font_A_P_vey2,<vector_font_R_P_vey2,<vector_font_K_P_vey2,<vector_font_Z_P_vey2,<vector_font_O_P_vey2,<vector_font_N_P_vey2,<vector_font_E_P_vey2
vector_font_prj_vey2_hi:	.byte >vector_font_D_P_vey2,>vector_font_A_P_vey2,>vector_font_R_P_vey2,>vector_font_K_P_vey2,>vector_font_Z_P_vey2,>vector_font_O_P_vey2,>vector_font_N_P_vey2,>vector_font_E_P_vey2

vector_logo_start:			.byte 0
vector_object_lines:		.byte 0						// how many lines are there in the current object we are drawing?
vector_object_points:		.byte 0						// how many points are there in the current object we are drawing?
vector_logo_objects_temp:	.byte 0						// we will use this as a temporary variable in the drawing routines whilst we are traversing the objects
vector_logo_objects:		.byte 7 					// how many objects are we going to draw? we will check for
vector_logo_coordinate_x_temp: 	.byte 0 				// used to add #30 to every object in the darkzone logo .. 
vector_logo_coordinate_x2_temp: .byte 0 				// we have to have a variable which we will use to sbc down towards left whilst we are drawing the logo's characters
vector_logo_coordinate_y_temp: 	.byte 0

vector_object_midpoint_x:	.byte 0

// -------------------------------------------------
// Vector text: AT
// -------------------------------------------------
// This data table holds the address reference to the character vector coordinates
// This section of the data is a pointer to the number of points that the object has and the individual polar coordinates that it has
vector_text_AT_x_lo: 		.byte <vector_font_A__x,<vector_font_T__x
vector_text_AT_x_hi:		.byte >vector_font_A__x,>vector_font_T__x
vector_text_AT_y_lo:		.byte <vector_font_A__y,<vector_font_T__y
vector_text_AT_y_hi:		.byte >vector_font_A__y,>vector_font_T__y
vector_text_AT_z_lo:		.byte <vector_font_A__z,<vector_font_T__z
vector_text_AT_z_hi:		.byte >vector_font_A__z,>vector_font_T__z
vector_text_AT_n_lo:		.byte <vector_font_A__n,<vector_font_T__n
vector_text_AT_n_hi:		.byte >vector_font_A__n,>vector_font_T__n
// This section of the data is a pointer to the object's line segments. E.g the number and structure of the object's lines that has to be drawn
vector_text_AT_l_lo: 		.byte <vector_font_A__l,<vector_font_T__l
vector_text_AT_l_hi: 		.byte >vector_font_A__l,>vector_font_T__l
vector_text_AT_x1_lo: 		.byte <vector_font_A_x1,<vector_font_T_x1
vector_text_AT_x1_hi: 		.byte >vector_font_A_x1,>vector_font_T_x1
vector_text_AT_x2_lo: 		.byte <vector_font_A_x2,<vector_font_T_x2
vector_text_AT_x2_hi: 		.byte >vector_font_A_x2,>vector_font_T_x2
vector_text_AT_y1_lo:		.byte <vector_font_A_y1,<vector_font_T_y1
vector_text_AT_y1_hi:		.byte >vector_font_A_y1,>vector_font_T_y1
vector_text_AT_y2_lo: 		.byte <vector_font_A_y2,<vector_font_T_y2
vector_text_AT_y2_hi: 		.byte >vector_font_A_y2,>vector_font_T_y2
// This seciton of the data is a pointer to the object's rotated polar coordinates. This will be updated by the main rotation routine and stored in the objects data structure
vector_text_AT_rot__vex_lo:	.byte <vector_font_A_R__vex,<vector_font_T_R__vex
vector_text_AT_rot__vex_hi:	.byte >vector_font_A_R__vex,>vector_font_T_R__vex
vector_text_AT_rot_vexx_lo:	.byte <vector_font_A_R_vexx,<vector_font_T_R_vexx
vector_text_AT_rot_vexx_hi:	.byte >vector_font_A_R_vexx,>vector_font_T_R_vexx
vector_text_AT_rot__vey_lo:	.byte <vector_font_A_R__vey,<vector_font_T_R__vey
vector_text_AT_rot__vey_hi:	.byte >vector_font_A_R__vey,>vector_font_T_R__vey
vector_text_AT_rot_vey2_lo:	.byte <vector_font_A_R_vey2,<vector_font_T_R_vey2
vector_text_AT_rot_vey2_hi:	.byte >vector_font_A_R_vey2,>vector_font_T_R_vey2
// This seciton of the data is a pointer to the object's projected coordinates. This will be updated by the update coordinates routine, which will then store the projected coordinates in the objects data structure
vector_text_AT_prj__vex_lo:	.byte <vector_font_A_P__vex,<vector_font_T_P__vex
vector_text_AT_prj__vex_hi:	.byte >vector_font_A_P__vex,>vector_font_T_P__vex
vector_text_AT_prj_vexx_lo:	.byte <vector_font_A_P_vexx,<vector_font_T_P_vexx
vector_text_AT_prj_vexx_hi:	.byte >vector_font_A_P_vexx,>vector_font_T_P_vexx
vector_text_AT_prj__vey_lo:	.byte <vector_font_A_P__vey,<vector_font_T_P__vey
vector_text_AT_prj__vey_hi:	.byte >vector_font_A_P__vey,>vector_font_T_P__vey
vector_text_AT_prj_vey2_lo:	.byte <vector_font_A_P_vey2,<vector_font_T_P_vey2
vector_text_AT_prj_vey2_hi:	.byte >vector_font_A_P_vey2,>vector_font_T_P_vey2

vector_AT_logo_start:				.byte 0
vector_AT_object_lines:				.byte 0						// how many lines are there in the current object we are drawing?
vector_AT_object_points:			.byte 0						// how many points are there in the current object we are drawing?
vector_AT_logo_objects_temp:		.byte 0						// we will use this as a temporary variable in the drawing routines whilst we are traversing the objects
vector_AT_logo_objects:				.byte 1 					// how many objects are we going to draw? we will check for
vector_AT_logo_coordinate_x_temp: 	.byte 0 					// used to add #30 to every object in the darkzone logo .. 
vector_AT_logo_coordinate_x2_temp: 	.byte 0 					// we have to have a variable which we will use to sbc down towards left whilst we are drawing the logo's characters
vector_AT_logo_coordinate_y_temp: 	.byte 0
vector_AT_object_midpoint_x:		.byte 0

// -------------------------------------------------
// Vector text: SYNTAX
// -------------------------------------------------
// This data table holds the address reference to the character vector coordinates
// This section of the data is a pointer to the number of points that the object has and the individual polar coordinates that it has
vector_text_SYNTAX_x_lo: 		.byte <vector_font_S__x,<vector_font_Y__x,<vector_font_N__x,<vector_font_T__x,<vector_font_A__x,<vector_font_X__x
vector_text_SYNTAX_x_hi:		.byte >vector_font_S__x,>vector_font_Y__x,>vector_font_N__x,>vector_font_T__x,>vector_font_A__x,>vector_font_X__x
vector_text_SYNTAX_y_lo:		.byte <vector_font_S__y,<vector_font_Y__y,<vector_font_N__y,<vector_font_T__y,<vector_font_A__y,<vector_font_X__y
vector_text_SYNTAX_y_hi:		.byte >vector_font_S__y,>vector_font_Y__y,>vector_font_N__y,>vector_font_T__y,>vector_font_A__y,>vector_font_X__y
vector_text_SYNTAX_z_lo:		.byte <vector_font_S__z,<vector_font_Y__z,<vector_font_N__z,<vector_font_T__z,<vector_font_A__z,<vector_font_X__z
vector_text_SYNTAX_z_hi:		.byte >vector_font_S__z,>vector_font_Y__z,>vector_font_N__z,>vector_font_T__z,>vector_font_A__z,>vector_font_X__z
vector_text_SYNTAX_n_lo:		.byte <vector_font_S__n,<vector_font_Y__n,<vector_font_N__n,<vector_font_T__n,<vector_font_A__n,<vector_font_X__n
vector_text_SYNTAX_n_hi:		.byte >vector_font_S__n,>vector_font_Y__n,>vector_font_N__n,>vector_font_T__n,>vector_font_A__n,>vector_font_X__n
// This section of the data is a pointer to the object's line segments. E.g the number and structure of the object's lines that has to be drawn
vector_text_SYNTAX_l_lo: 		.byte <vector_font_S__l,<vector_font_Y__l,<vector_font_N__l,<vector_font_T__l,<vector_font_A__l,<vector_font_X__l
vector_text_SYNTAX_l_hi: 		.byte >vector_font_S__l,>vector_font_Y__l,>vector_font_N__l,>vector_font_T__l,>vector_font_A__l,>vector_font_X__l
vector_text_SYNTAX_x1_lo: 		.byte <vector_font_S_x1,<vector_font_Y_x1,<vector_font_N_x1,<vector_font_T_x1,<vector_font_A_x1,<vector_font_X_x1
vector_text_SYNTAX_x1_hi: 		.byte >vector_font_S_x1,>vector_font_Y_x1,>vector_font_N_x1,>vector_font_T_x1,>vector_font_A_x1,>vector_font_X_x1
vector_text_SYNTAX_x2_lo: 		.byte <vector_font_S_x2,<vector_font_Y_x2,<vector_font_N_x2,<vector_font_T_x2,<vector_font_A_x2,<vector_font_X_x2
vector_text_SYNTAX_x2_hi: 		.byte >vector_font_S_x2,>vector_font_Y_x2,>vector_font_N_x2,>vector_font_T_x2,>vector_font_A_x2,>vector_font_X_x2
vector_text_SYNTAX_y1_lo:		.byte <vector_font_S_y1,<vector_font_Y_y1,<vector_font_N_y1,<vector_font_T_y1,<vector_font_A_y1,<vector_font_X_y1
vector_text_SYNTAX_y1_hi:		.byte >vector_font_S_y1,>vector_font_Y_y1,>vector_font_N_y1,>vector_font_T_y1,>vector_font_A_y1,>vector_font_X_y1
vector_text_SYNTAX_y2_lo: 		.byte <vector_font_S_y2,<vector_font_Y_y2,<vector_font_N_y2,<vector_font_T_y2,<vector_font_A_y2,<vector_font_X_y2
vector_text_SYNTAX_y2_hi: 		.byte >vector_font_S_y2,>vector_font_Y_y2,>vector_font_N_y2,>vector_font_T_y2,>vector_font_A_y2,>vector_font_X_y2
// This seciton of the data is a pointer to the object's rotated polar coordinates. This will be updated by the main rotation routine and stored in the objects data structure
vector_text_SYNTAX_rot__vex_lo:	.byte <vector_font_S_R__vex,<vector_font_Y_R__vex,<vector_font_N_R__vex,<vector_font_T_R__vex,<vector_font_A_R__vex,<vector_font_X_R__vex
vector_text_SYNTAX_rot__vex_hi:	.byte >vector_font_S_R__vex,>vector_font_Y_R__vex,>vector_font_N_R__vex,>vector_font_T_R__vex,>vector_font_A_R__vex,>vector_font_X_R__vex
vector_text_SYNTAX_rot_vexx_lo:	.byte <vector_font_S_R_vexx,<vector_font_Y_R_vexx,<vector_font_N_R_vexx,<vector_font_T_R_vexx,<vector_font_A_R_vexx,<vector_font_X_R_vexx
vector_text_SYNTAX_rot_vexx_hi:	.byte >vector_font_S_R_vexx,>vector_font_Y_R_vexx,>vector_font_N_R_vexx,>vector_font_T_R_vexx,>vector_font_A_R_vexx,>vector_font_X_R_vexx
vector_text_SYNTAX_rot__vey_lo:	.byte <vector_font_S_R__vey,<vector_font_Y_R__vey,<vector_font_N_R__vey,<vector_font_T_R__vey,<vector_font_A_R__vey,<vector_font_X_R__vey
vector_text_SYNTAX_rot__vey_hi:	.byte >vector_font_S_R__vey,>vector_font_Y_R__vey,>vector_font_N_R__vey,>vector_font_T_R__vey,>vector_font_A_R__vey,>vector_font_X_R__vey
vector_text_SYNTAX_rot_vey2_lo:	.byte <vector_font_S_R_vey2,<vector_font_Y_R_vey2,<vector_font_N_R_vey2,<vector_font_T_R_vey2,<vector_font_A_R_vey2,<vector_font_X_R_vey2
vector_text_SYNTAX_rot_vey2_hi:	.byte >vector_font_S_R_vey2,>vector_font_Y_R_vey2,>vector_font_N_R_vey2,>vector_font_T_R_vey2,>vector_font_A_R_vey2,>vector_font_X_R_vey2
// This seciton of the data is a pointer to the object's projected coordinates. This will be updated by the update coordinates routine, which will then store the projected coordinates in the objects data structure
vector_text_SYNTAX_prj__vex_lo:	.byte <vector_font_S_P__vex,<vector_font_Y_P__vex,<vector_font_N_P__vex,<vector_font_T_P__vex,<vector_font_A_P__vex,<vector_font_X_P__vex
vector_text_SYNTAX_prj__vex_hi:	.byte >vector_font_S_P__vex,>vector_font_Y_P__vex,>vector_font_N_P__vex,>vector_font_T_P__vex,>vector_font_A_P__vex,>vector_font_X_P__vex
vector_text_SYNTAX_prj_vexx_lo:	.byte <vector_font_S_P_vexx,<vector_font_Y_P_vexx,<vector_font_N_P_vexx,<vector_font_T_P_vexx,<vector_font_A_P_vexx,<vector_font_X_P_vexx
vector_text_SYNTAX_prj_vexx_hi:	.byte >vector_font_S_P_vexx,>vector_font_Y_P_vexx,>vector_font_N_P_vexx,>vector_font_T_P_vexx,>vector_font_A_P_vexx,>vector_font_X_P_vexx
vector_text_SYNTAX_prj__vey_lo:	.byte <vector_font_S_P__vey,<vector_font_Y_P__vey,<vector_font_N_P__vey,<vector_font_T_P__vey,<vector_font_A_P__vey,<vector_font_X_P__vey
vector_text_SYNTAX_prj__vey_hi:	.byte >vector_font_S_P__vey,>vector_font_Y_P__vey,>vector_font_N_P__vey,>vector_font_T_P__vey,>vector_font_A_P__vey,>vector_font_X_P__vey
vector_text_SYNTAX_prj_vey2_lo:	.byte <vector_font_S_P_vey2,<vector_font_Y_P_vey2,<vector_font_N_P_vey2,<vector_font_T_P_vey2,<vector_font_A_P_vey2,<vector_font_X_P_vey2
vector_text_SYNTAX_prj_vey2_hi:	.byte >vector_font_S_P_vey2,>vector_font_Y_P_vey2,>vector_font_N_P_vey2,>vector_font_T_P_vey2,>vector_font_A_P_vey2,>vector_font_X_P_vey2

vector_SYNTAX_logo_start:				.byte 0
vector_SYNTAX_object_lines:				.byte 0						// how many lines are there in the current object we are drawing?
vector_SYNTAX_object_points:			.byte 0						// how many points are there in the current object we are drawing?
vector_SYNTAX_logo_objects_temp:		.byte 0						// we will use this as a temporary variable in the drawing routines whilst we are traversing the objects
vector_SYNTAX_logo_objects:				.byte 5 					// how many objects are we going to draw? we will check for
vector_SYNTAX_logo_coordinate_x_temp: 	.byte 0 					// used to add #30 to every object in the darkzone logo .. 
vector_SYNTAX_logo_coordinate_x2_temp: 	.byte 0 					// we have to have a variable which we will use to sbc down towards left whilst we are drawing the logo's characters
vector_SYNTAX_logo_coordinate_y_temp: 	.byte 0
vector_SYNTAX_object_midpoint_x:		.byte 0

// -------------------------------------------------
// Vector text: *2019*
// -------------------------------------------------
// This data table holds the address reference to the character vector coordinates
// This section of the data is a pointer to the number of points that the object has and the individual polar coordinates that it has
vector_text_2019_x_lo: 			.byte <vector_font_2__x,<vector_font_O__x,<vector_font_1__x,<vector_font_9__x
vector_text_2019_x_hi:			.byte >vector_font_2__x,>vector_font_O__x,>vector_font_1__x,>vector_font_9__x
vector_text_2019_y_lo:			.byte <vector_font_2__y,<vector_font_O__y,<vector_font_1__y,<vector_font_9__y
vector_text_2019_y_hi:			.byte >vector_font_2__y,>vector_font_O__y,>vector_font_1__y,>vector_font_9__y
vector_text_2019_z_lo:			.byte <vector_font_2__z,<vector_font_O__z,<vector_font_1__z,<vector_font_9__z
vector_text_2019_z_hi:			.byte >vector_font_2__z,>vector_font_O__z,>vector_font_1__z,>vector_font_9__z
vector_text_2019_n_lo:			.byte <vector_font_2__n,<vector_font_O__n,<vector_font_1__n,<vector_font_9__n
vector_text_2019_n_hi:			.byte >vector_font_2__n,>vector_font_O__n,>vector_font_1__n,>vector_font_9__n
// This section of the data is a pointer to the object's line segments. E.g the number and structure of the object's lines that has to be drawn
vector_text_2019_l_lo: 			.byte <vector_font_2__l,<vector_font_O__l,<vector_font_1__l,<vector_font_9__l
vector_text_2019_l_hi: 			.byte >vector_font_2__l,>vector_font_O__l,>vector_font_1__l,>vector_font_9__l
vector_text_2019_x1_lo: 		.byte <vector_font_2_x1,<vector_font_O_x1,<vector_font_1_x1,<vector_font_9_x1
vector_text_2019_x1_hi: 		.byte >vector_font_2_x1,>vector_font_O_x1,>vector_font_1_x1,>vector_font_9_x1
vector_text_2019_x2_lo: 		.byte <vector_font_2_x2,<vector_font_O_x2,<vector_font_1_x2,<vector_font_9_x2
vector_text_2019_x2_hi: 		.byte >vector_font_2_x2,>vector_font_O_x2,>vector_font_1_x2,>vector_font_9_x2
vector_text_2019_y1_lo:			.byte <vector_font_2_y1,<vector_font_O_y1,<vector_font_1_y1,<vector_font_9_y1
vector_text_2019_y1_hi:			.byte >vector_font_2_y1,>vector_font_O_y1,>vector_font_1_y1,>vector_font_9_y1
vector_text_2019_y2_lo: 		.byte <vector_font_2_y2,<vector_font_O_y2,<vector_font_1_y2,<vector_font_9_y2
vector_text_2019_y2_hi: 		.byte >vector_font_2_y2,>vector_font_O_y2,>vector_font_1_y2,>vector_font_9_y2
// This seciton of the data is a pointer to the object's rotated polar coordinates. This will be updated by the main rotation routine and stored in the objects data structure
vector_text_2019_rot__vex_lo:	.byte <vector_font_2_R__vex,<vector_font_O_R__vex,<vector_font_1_R__vex,<vector_font_9_R__vex
vector_text_2019_rot__vex_hi:	.byte >vector_font_2_R__vex,>vector_font_O_R__vex,>vector_font_1_R__vex,>vector_font_9_R__vex
vector_text_2019_rot_vexx_lo:	.byte <vector_font_2_R_vexx,<vector_font_O_R_vexx,<vector_font_1_R_vexx,<vector_font_9_R_vexx
vector_text_2019_rot_vexx_hi:	.byte >vector_font_2_R_vexx,>vector_font_O_R_vexx,>vector_font_1_R_vexx,>vector_font_9_R_vexx
vector_text_2019_rot__vey_lo:	.byte <vector_font_2_R__vey,<vector_font_O_R__vey,<vector_font_1_R__vey,<vector_font_9_R__vey
vector_text_2019_rot__vey_hi:	.byte >vector_font_2_R__vey,>vector_font_O_R__vey,>vector_font_1_R__vey,>vector_font_9_R__vey
vector_text_2019_rot_vey2_lo:	.byte <vector_font_2_R_vey2,<vector_font_O_R_vey2,<vector_font_1_R_vey2,<vector_font_9_R_vey2
vector_text_2019_rot_vey2_hi:	.byte >vector_font_2_R_vey2,>vector_font_O_R_vey2,>vector_font_1_R_vey2,>vector_font_9_R_vey2
// This seciton of the data is a pointer to the object's projected coordinates. This will be updated by the update coordinates routine, which will then store the projected coordinates in the objects data structure
vector_text_2019_prj__vex_lo:	.byte <vector_font_2_P__vex,<vector_font_O_P__vex,<vector_font_1_P__vex,<vector_font_9_P__vex
vector_text_2019_prj__vex_hi:	.byte >vector_font_2_P__vex,>vector_font_O_P__vex,>vector_font_1_P__vex,>vector_font_9_P__vex
vector_text_2019_prj_vexx_lo:	.byte <vector_font_2_P_vexx,<vector_font_O_P_vexx,<vector_font_1_P_vexx,<vector_font_9_P_vexx
vector_text_2019_prj_vexx_hi:	.byte >vector_font_2_P_vexx,>vector_font_O_P_vexx,>vector_font_1_P_vexx,>vector_font_9_P_vexx
vector_text_2019_prj__vey_lo:	.byte <vector_font_2_P__vey,<vector_font_O_P__vey,<vector_font_1_P__vey,<vector_font_9_P__vey
vector_text_2019_prj__vey_hi:	.byte >vector_font_2_P__vey,>vector_font_O_P__vey,>vector_font_1_P__vey,>vector_font_9_P__vey
vector_text_2019_prj_vey2_lo:	.byte <vector_font_2_P_vey2,<vector_font_O_P_vey2,<vector_font_1_P_vey2,<vector_font_9_P_vey2
vector_text_2019_prj_vey2_hi:	.byte >vector_font_2_P_vey2,>vector_font_O_P_vey2,>vector_font_1_P_vey2,>vector_font_9_P_vey2

vector_2019_logo_start:					.byte 0
vector_2019_object_lines:				.byte 0						// how many lines are there in the current object we are drawing?
vector_2019_object_points:				.byte 0						// how many points are there in the current object we are drawing?
vector_2019_logo_objects_temp:			.byte 0						// we will use this as a temporary variable in the drawing routines whilst we are traversing the objects
vector_2019_logo_objects:				.byte 3 					// how many objects are we going to draw? we will check for
vector_2019_logo_coordinate_x_temp: 	.byte 0 					// used to add #30 to every object in the darkzone logo .. 
vector_2019_logo_coordinate_x2_temp: 	.byte 0 					// we have to have a variable which we will use to sbc down towards left whilst we are drawing the logo's characters
vector_2019_logo_coordinate_y_temp: 	.byte 0
vector_2019_object_midpoint_x:			.byte 0


// -------------------------------------------------
// Vector font
// -------------------------------------------------
// This section holds the individual character data
vector_font_D__x:		.byte -10, 10, -10
vector_font_D__y:		.byte  20,  0, -20
vector_font_D__z:		.byte   0,  0,   0
vector_font_D__n:		.byte 	2 				// number of points in the object
vector_font_D__l:		.byte 2 				// number of lines in the object.  
vector_font_D_x1:		.byte 0,1,2
vector_font_D_y1:		.byte 0,1,2
vector_font_D_x2:   	.byte 1,2,0
vector_font_D_y2:   	.byte 1,2,0
vector_font_D_R__vex:	.byte 0,0,0 	// Rotated polar coordinates of the points that make up the object. Updated by the main rotation & projection routine. Does NOT correct for 320x200 screen matrix.
vector_font_D_R_vexx:	.byte 0,0,0
vector_font_D_R__vey:	.byte 0,0,0
vector_font_D_R_vey2:	.byte 0,0,0
vector_font_D_P__vex:	.byte 0,0,0 	// Projected coordinates of the points that make up the object. Updated by the 'update coordinate routine'. This has has the screen coordinates of the points and will be used by the drawing routine. 
vector_font_D_P_vexx:	.byte 0,0,0
vector_font_D_P__vey:	.byte 0,0,0
vector_font_D_P_vey2:	.byte 0,0,0

vector_font_A__x:		.byte -10,  0,  10,  -8,   8
vector_font_A__y:		.byte -20, 20, -20, -10, -10
vector_font_A__z:		.byte   0,  0,   0,   0,   0
vector_font_A__n:		.byte 4
vector_font_A__l:		.byte 2
vector_font_A_x1:		.byte 0,1,3
vector_font_A_y1:		.byte 0,1,3
vector_font_A_x2:   	.byte 1,2,4
vector_font_A_y2:   	.byte 1,2,4
vector_font_A_R__vex:	.byte 0,0,0,0,0 	// Rotated polar coordinates of the points that make up the object. Updated by the main rotation & projection routine. Does NOT correct for 320x200 screen matrix.
vector_font_A_R_vexx:	.byte 0,0,0,0,0
vector_font_A_R__vey:	.byte 0,0,0,0,0
vector_font_A_R_vey2:	.byte 0,0,0,0,0
vector_font_A_P__vex:	.byte 0,0,0,0,0 	// Projected coordinates of the points that make up the object. Updated by the 'update coordinate routine'. This has has the screen coordinates of the points and will be used by the drawing routine. 
vector_font_A_P_vexx:	.byte 0,0,0,0,0
vector_font_A_P__vey:	.byte 0,0,0,0,0
vector_font_A_P_vey2:	.byte 0,0,0,0,0

vector_font_R__x:		.byte -10, -10, 10, -10,  10
vector_font_R__y:		.byte -20,  20,  8,  -5, -20
vector_font_R__z:		.byte   0,   0,  0,   0,   0
vector_font_R__n:		.byte 4
vector_font_R__l:		.byte 3
vector_font_R_x1:		.byte 0,1,2,3
vector_font_R_y1:		.byte 0,1,2,3
vector_font_R_x2:   	.byte 1,2,3,4
vector_font_R_y2:   	.byte 1,2,3,4
vector_font_R_R__vex:	.byte 0,0,0,0,0 	// Rotated polar coordinates of the points that make up the object. Updated by the main rotation & projection routine. Does NOT correct for 320x200 screen matrix.
vector_font_R_R_vexx:	.byte 0,0,0,0,0
vector_font_R_R__vey:	.byte 0,0,0,0,0
vector_font_R_R_vey2:	.byte 0,0,0,0,0
vector_font_R_P__vex:	.byte 0,0,0,0,0 	// Projected coordinates of the points that make up the object. Updated by the 'update coordinate routine'. This has has the screen coordinates of the points and will be used by the drawing routine. 
vector_font_R_P_vexx:	.byte 0,0,0,0,0
vector_font_R_P__vey:	.byte 0,0,0,0,0
vector_font_R_P_vey2:	.byte 0,0,0,0,0

vector_font_K__x:		.byte -10, -10, -10, 10,  10
vector_font_K__y:		.byte -20,  20,   0, 20, -20
vector_font_K__z:		.byte   0,   0,   0,  0,   0
vector_font_K__n:		.byte 4
vector_font_K__l:		.byte 2
vector_font_K_x1:		.byte 0,2,2
vector_font_K_y1:		.byte 0,2,2
vector_font_K_x2:   	.byte 1,3,4
vector_font_K_y2:   	.byte 1,3,4
vector_font_K_R__vex:	.byte 0,0,0,0,0 	// Rotated polar coordinates of the points that make up the object. Updated by the main rotation & projection routine. Does NOT correct for 320x200 screen matrix.
vector_font_K_R_vexx:	.byte 0,0,0,0,0
vector_font_K_R__vey:	.byte 0,0,0,0,0
vector_font_K_R_vey2:	.byte 0,0,0,0,0
vector_font_K_P__vex:	.byte 0,0,0,0,0 	// Projected coordinates of the points that make up the object. Updated by the 'update coordinate routine'. This has has the screen coordinates of the points and will be used by the drawing routine. 
vector_font_K_P_vexx:	.byte 0,0,0,0,0
vector_font_K_P__vey:	.byte 0,0,0,0,0
vector_font_K_P_vey2:	.byte 0,0,0,0,0

vector_font_Z__x:		.byte -10, 10, -10,  10
vector_font_Z__y:		.byte  20, 20, -20, -20
vector_font_Z__z:		.byte   0,  0,   0,   0
vector_font_Z__n:		.byte 3
vector_font_Z__l:		.byte 2
vector_font_Z_x1:		.byte 0,1,2
vector_font_Z_y1:		.byte 0,1,2
vector_font_Z_x2:   	.byte 1,2,3
vector_font_Z_y2:   	.byte 1,2,3
vector_font_Z_R__vex:	.byte 0,0,0,0 	// Rotated polar coordinates of the points that make up the object. Updated by the main rotation & projection routine. Does NOT correct for 320x200 screen matrix.
vector_font_Z_R_vexx:	.byte 0,0,0,0
vector_font_Z_R__vey:	.byte 0,0,0,0
vector_font_Z_R_vey2:	.byte 0,0,0,0
vector_font_Z_P__vex:	.byte 0,0,0,0 	// Projected coordinates of the points that make up the object. Updated by the 'update coordinate routine'. This has has the screen coordinates of the points and will be used by the drawing routine. 
vector_font_Z_P_vexx:	.byte 0,0,0,0
vector_font_Z_P__vey:	.byte 0,0,0,0
vector_font_Z_P_vey2:	.byte 0,0,0,0

vector_font_O__x:		.byte -10, -10, 10,  10
vector_font_O__y:		.byte -20,  20, 20, -20
vector_font_O__z:		.byte   0,   0,  0,   0
vector_font_O__n:		.byte 3
vector_font_O__l:		.byte 3
vector_font_O_x1:		.byte 0,1,2,3
vector_font_O_y1:		.byte 0,1,2,3
vector_font_O_x2:   	.byte 1,2,3,0
vector_font_O_y2:   	.byte 1,2,3,0
vector_font_O_R__vex:	.byte 0,0,0,0 	// Rotated polar coordinates of the points that make up the object. Updated by the main rotation & projection routine. Does NOT correct for 320x200 screen matrix.
vector_font_O_R_vexx:	.byte 0,0,0,0
vector_font_O_R__vey:	.byte 0,0,0,0
vector_font_O_R_vey2:	.byte 0,0,0,0
vector_font_O_P__vex:	.byte 0,0,0,0 	// Projected coordinates of the points that make up the object. Updated by the 'update coordinate routine'. This has has the screen coordinates of the points and will be used by the drawing routine. 
vector_font_O_P_vexx:	.byte 0,0,0,0
vector_font_O_P__vey:	.byte 0,0,0,0
vector_font_O_P_vey2:	.byte 0,0,0,0

vector_font_N__x:		.byte -10, -10,  10, 10
vector_font_N__y:		.byte -20,  20, -20, 20
vector_font_N__z:		.byte   0,   0,   0,  0
vector_font_N__n:		.byte 3
vector_font_N__l:		.byte 2
vector_font_N_x1:		.byte 0,1,2
vector_font_N_y1:		.byte 0,1,2
vector_font_N_x2:   	.byte 1,2,3
vector_font_N_y2:   	.byte 1,2,3
vector_font_N_R__vex:	.byte 0,0,0,0 	// Rotated polar coordinates of the points that make up the object. Updated by the main rotation & projection routine. Does NOT correct for 320x200 screen matrix.
vector_font_N_R_vexx:	.byte 0,0,0,0
vector_font_N_R__vey:	.byte 0,0,0,0
vector_font_N_R_vey2:	.byte 0,0,0,0
vector_font_N_P__vex:	.byte 0,0,0,0 	// Projected coordinates of the points that make up the object. Updated by the 'update coordinate routine'. This has has the screen coordinates of the points and will be used by the drawing routine. 
vector_font_N_P_vexx:	.byte 0,0,0,0
vector_font_N_P__vey:	.byte 0,0,0,0
vector_font_N_P_vey2:	.byte 0,0,0,0

vector_font_E__x:		.byte  10, -10, 10, 10
vector_font_E__y:		.byte -20,   0, 20,  0
vector_font_E__z:		.byte   0,   0,  0,  0
vector_font_E__n:		.byte 3
vector_font_E__l:		.byte 2
vector_font_E_x1:		.byte 0,1,1
vector_font_E_y1:		.byte 0,1,1
vector_font_E_x2:   	.byte 1,2,3
vector_font_E_y2:   	.byte 1,2,3
vector_font_E_R__vex:	.byte 0,0,0,0 	// Rotated polar coordinates of the points that make up the object. Updated by the main rotation & projection routine. Does NOT correct for 320x200 screen matrix.
vector_font_E_R_vexx:	.byte 0,0,0,0
vector_font_E_R__vey:	.byte 0,0,0,0
vector_font_E_R_vey2:	.byte 0,0,0,0
vector_font_E_P__vex:	.byte 0,0,0,0 	// Projected coordinates of the points that make up the object. Updated by the 'update coordinate routine'. This has has the screen coordinates of the points and will be used by the drawing routine. 
vector_font_E_P_vexx:	.byte 0,0,0,0
vector_font_E_P__vey:	.byte 0,0,0,0
vector_font_E_P_vey2:	.byte 0,0,0,0

// NOT CHECKED YET
vector_font_S__x:		.byte -10, 10, -10, 10, -10,  10
vector_font_S__y:		.byte  20, 20,   0,  0, -20, -20
vector_font_S__z:		.byte   0,  0,   0,  0,   0,   0
vector_font_S__n:		.byte 5 			// number of points in the object
vector_font_S__l:		.byte 4				// number of lines in the object. 
vector_font_S_x1:		.byte 0,0,2,3,4
vector_font_S_y1:		.byte 0,0,2,3,4
vector_font_S_x2:   	.byte 1,2,3,5,5
vector_font_S_y2:   	.byte 1,2,3,5,5
vector_font_S_R__vex:	.byte 0,0,0,0,0,0
vector_font_S_R_vexx:	.byte 0,0,0,0,0,0
vector_font_S_R__vey:	.byte 0,0,0,0,0,0
vector_font_S_R_vey2:	.byte 0,0,0,0,0,0
vector_font_S_P__vex:	.byte 0,0,0,0,0,0
vector_font_S_P_vexx:	.byte 0,0,0,0,0,0
vector_font_S_P__vey:	.byte 0,0,0,0,0,0
vector_font_S_P_vey2:	.byte 0,0,0,0,0,0

//// NOT CHECKED YET
//vector_font_S__x:		.byte -10, 10, -10, 10 
//vector_font_S__y:		.byte -20, -5,  -5, 20
//vector_font_S__z:		.byte 0  ,  0,   0,  0
//vector_font_S__n:		.byte 3 			// number of points in the object
//vector_font_S__l:		.byte 2				// number of lines in the object. 
//vector_font_S_x1:		.byte 0,1,2
//vector_font_S_y1:		.byte 0,1,2
//vector_font_S_x2:   	.byte 1,2,3
//vector_font_S_y2:   	.byte 1,2,3
//vector_font_S_R__vex:	.byte 0,0,0,0
//vector_font_S_R_vexx:	.byte 0,0,0,0
//vector_font_S_R__vey:	.byte 0,0,0,0
//vector_font_S_R_vey2:	.byte 0,0,0,0
//vector_font_S_P__vex:	.byte 0,0,0,0
//vector_font_S_P_vexx:	.byte 0,0,0,0
//vector_font_S_P__vey:	.byte 0,0,0,0
//vector_font_S_P_vey2:	.byte 0,0,0,0


// NOT CHECKED YET
vector_font_Y__x:		.byte -10, 0, 10,   0
vector_font_Y__y:		.byte  20, 0, 20, -20
vector_font_Y__z:		.byte   0, 0,  0,   0
vector_font_Y__n:		.byte 3 			// number of points in the object
vector_font_Y__l:		.byte 2				// number of lines in the object. 
vector_font_Y_x1:		.byte 0,1,1
vector_font_Y_y1:		.byte 0,1,1
vector_font_Y_x2:   	.byte 1,2,3
vector_font_Y_y2:   	.byte 1,2,3
vector_font_Y_R__vex:	.byte 0,0,0,0
vector_font_Y_R_vexx:	.byte 0,0,0,0
vector_font_Y_R__vey:	.byte 0,0,0,0
vector_font_Y_R_vey2:	.byte 0,0,0,0
vector_font_Y_P__vex:	.byte 0,0,0,0
vector_font_Y_P_vexx:	.byte 0,0,0,0
vector_font_Y_P__vey:	.byte 0,0,0,0
vector_font_Y_P_vey2:	.byte 0,0,0,0

// NOT CHECKED YET
vector_font_T__x:		.byte -10, 10,  0,   0
vector_font_T__y:		.byte  20, 20, 20, -20
vector_font_T__z:		.byte   0,  0,  0,   0
vector_font_T__n:		.byte 3 			// number of points in the object
vector_font_T__l:		.byte 1				// number of lines in the object. 
vector_font_T_x1:		.byte 0,2
vector_font_T_y1:		.byte 0,2
vector_font_T_x2:   	.byte 1,3
vector_font_T_y2:   	.byte 1,3
vector_font_T_R__vex:	.byte 0,0,0,0
vector_font_T_R_vexx:	.byte 0,0,0,0
vector_font_T_R__vey:	.byte 0,0,0,0
vector_font_T_R_vey2:	.byte 0,0,0,0
vector_font_T_P__vex:	.byte 0,0,0,0
vector_font_T_P_vexx:	.byte 0,0,0,0
vector_font_T_P__vey:	.byte 0,0,0,0
vector_font_T_P_vey2:	.byte 0,0,0,0

// NOT CHECKED YET
vector_font_X__x:		.byte -10,  10, -10, 10
vector_font_X__y:		.byte  20, -20, -20, 20
vector_font_X__z:		.byte   0,   0,   0,  0
vector_font_X__n:		.byte 3			// number of points in the object
vector_font_X__l:		.byte 1				// number of lines in the object. 
vector_font_X_x1:		.byte 0,2
vector_font_X_y1:		.byte 0,2
vector_font_X_x2:   	.byte 1,3
vector_font_X_y2:   	.byte 1,3
vector_font_X_R__vex:	.byte 0,0,0,0
vector_font_X_R_vexx:	.byte 0,0,0,0
vector_font_X_R__vey:	.byte 0,0,0,0
vector_font_X_R_vey2:	.byte 0,0,0,0
vector_font_X_P__vex:	.byte 0,0,0,0
vector_font_X_P_vexx:	.byte 0,0,0,0
vector_font_X_P__vey:	.byte 0,0,0,0
vector_font_X_P_vey2:	.byte 0,0,0,0

// NOT CHECKED YET
vector_font_2__x:		.byte -10, 10, -10,  10
vector_font_2__y:		.byte  10, 20, -20, -20
vector_font_2__z:		.byte   0,  0,   0,   0
vector_font_2__n:		.byte 3  			// number of points in the object
vector_font_2__l:		.byte 2			// number of lines in the object. 
vector_font_2_x1:		.byte 0,1,2
vector_font_2_y1:		.byte 0,1,2
vector_font_2_x2:   	.byte 1,2,3
vector_font_2_y2:   	.byte 1,2,3
vector_font_2_R__vex:	.byte 0,0,0,0
vector_font_2_R_vexx:	.byte 0,0,0,0
vector_font_2_R__vey:	.byte 0,0,0,0
vector_font_2_R_vey2:	.byte 0,0,0,0
vector_font_2_P__vex:	.byte 0,0,0,0
vector_font_2_P_vexx:	.byte 0,0,0,0
vector_font_2_P__vey:	.byte 0,0,0,0
vector_font_2_P_vey2:	.byte 0,0,0,0

// NOT CHECKED YET
vector_font_1__x:		.byte -5,  5,   0 
vector_font_1__y:		.byte 10, 20, -20
vector_font_1__z:		.byte  0,  0,   0
vector_font_1__n:		.byte 2 			// number of points in the object
vector_font_1__l:		.byte 1			// number of lines in the object. 
vector_font_1_x1:		.byte 0,1
vector_font_1_y1:		.byte 0,1
vector_font_1_x2:   	.byte 1,2
vector_font_1_y2:   	.byte 1,2
vector_font_1_R__vex:	.byte 0,0,0
vector_font_1_R_vexx:	.byte 0,0,0
vector_font_1_R__vey:	.byte 0,0,0
vector_font_1_R_vey2:	.byte 0,0,0
vector_font_1_P__vex:	.byte 0,0,0
vector_font_1_P_vexx:	.byte 0,0,0
vector_font_1_P__vey:	.byte 0,0,0
vector_font_1_P_vey2:	.byte 0,0,0

// NOT CHECKED YET
vector_font_9__x:		.byte -10,  0, 10, 0,   0 
vector_font_9__y:		.byte  10, 20, 10, 0, -20
vector_font_9__z:		.byte   0,  0,  0, 0,   0
vector_font_9__n:		.byte 4 			// number of points in the object
vector_font_9__l:		.byte 4			// number of lines in the object. 
vector_font_9_x1:		.byte 0,1,2,3,2
vector_font_9_y1:		.byte 0,1,2,3,2
vector_font_9_x2:   	.byte 1,2,3,0,4
vector_font_9_y2:   	.byte 1,2,3,0,4
vector_font_9_R__vex:	.byte 0,0,0,0,0
vector_font_9_R_vexx:	.byte 0,0,0,0,0
vector_font_9_R__vey:	.byte 0,0,0,0,0
vector_font_9_R_vey2:	.byte 0,0,0,0,0
vector_font_9_P__vex:	.byte 0,0,0,0,0
vector_font_9_P_vexx:	.byte 0,0,0,0,0
vector_font_9_P__vey:	.byte 0,0,0,0,0
vector_font_9_P_vey2:	.byte 0,0,0,0,0

// NOT CHECKED YET
vector_font_STAR__x:		.byte -10, 0, 10,  0
vector_font_STAR__y:		.byte   0, 5,  0, -5
vector_font_STAR__z:		.byte   0, 0,  0,  0
vector_font_STAR__n:		.byte 3 			// number of points in the object
vector_font_STAR__l:		.byte 3			// number of lines in the object. 
vector_font_STAR_x1:		.byte 0,1,2,3
vector_font_STAR_y1:		.byte 0,1,2,3
vector_font_STAR_x2:   		.byte 1,2,3,0
vector_font_STAR_y2:   		.byte 1,2,3,0
vector_font_STAR_R__vex:	.byte 0,0,0,0
vector_font_STAR_R_vexx:	.byte 0,0,0,0
vector_font_STAR_R__vey:	.byte 0,0,0,0
vector_font_STAR_R_vey2:	.byte 0,0,0,0
vector_font_STAR_P__vex:	.byte 0,0,0,0
vector_font_STAR_P_vexx:	.byte 0,0,0,0
vector_font_STAR_P__vey:	.byte 0,0,0,0
vector_font_STAR_P_vey2:	.byte 0,0,0,0


//// NOT CHECKED YET
//vector_font_X__x:		.byte
//vector_font_X__y:		.byte
//vector_font_X__z:		.byte
//vector_font_X__n:		.byte  			// number of points in the object
//vector_font_X__l:		.byte 			// number of lines in the object. 
//vector_font_X_x1:		.byte 
//vector_font_X_y1:		.byte 
//vector_font_X_x2:   	.byte 
//vector_font_X_y2:   	.byte 
//vector_font_X_R__vex:	.byte 0,0,0,0
//vector_font_X_R_vexx:	.byte 0,0,0,0
//vector_font_X_R__vey:	.byte 0,0,0,0
//vector_font_X_R_vey2:	.byte 0,0,0,0
//vector_font_X_P__vex:	.byte 0,0,0,0
//vector_font_X_P_vexx:	.byte 0,0,0,0
//vector_font_X_P__vey:	.byte 0,0,0,0
//vector_font_X_P_vey2:	.byte 0,0,0,0

// all values from 0 to 255 are computed, though not necessary 
projpos:
	.byte  64 , 63 , 63 , 63 , 62 , 62
	.byte  62 , 61 , 61 , 61 , 60 , 60
	.byte  60 , 60 , 59 , 59 , 59 , 58
	.byte  58 , 58 , 58 , 57 , 57 , 57
	.byte  57 , 56 , 56 , 56 , 56 , 55
	.byte  55 , 55 , 55 , 54 , 54 , 54
	.byte  54 , 54 , 53 , 53 , 53 , 53
	.byte  52 , 52 , 52 , 52 , 52 , 51
	.byte  51 , 51 , 51 , 50 , 50 , 50
	.byte  50 , 50 , 50 , 49 , 49 , 49
	.byte  49 , 49 , 48 , 48 , 48 , 48
	.byte  48 , 47 , 47 , 47 , 47 , 47
	.byte  47 , 46 , 46 , 46 , 46 , 46
	.byte  46 , 45 , 45 , 45 , 45 , 45
	.byte  45 , 44 , 44 , 44 , 44 , 44
	.byte  44 , 43 , 43 , 43 , 43 , 43
	.byte  43 , 43 , 42 , 42 , 42 , 42
	.byte  42 , 42 , 42 , 41 , 41 , 41
	.byte  41 , 41 , 41 , 41 , 41 , 40
	.byte  40 , 40 , 40 , 40 , 40 , 40
	// **********************

	.byte  40 , 39 , 39 , 39 , 39 , 39
	.byte  39 , 39 , 39 , 38 , 38 , 38
	.byte  38 , 38 , 38 , 38 , 38 , 37
	.byte  37 , 37 , 37 , 37 , 37 , 37
	.byte  37 , 37 , 36 , 36 , 36 , 36
	.byte  36 , 36 , 36 , 36 , 36 , 36
	.byte  35 , 35 , 35 , 35 , 35 , 35
	.byte  35 , 35 , 35 , 35 , 34 , 34
	.byte  34 , 34 , 34 , 34 , 34 , 34
	.byte  34 , 34 , 34 , 33 , 33 , 33
	.byte  33 , 33 , 33 , 33 , 33 , 33
	.byte  33 , 33 , 32 , 32 , 32 , 32
	.byte  32 , 32 , 32 , 32 , 32 , 32
	.byte  32 , 32 , 32 , 31 , 31 , 31
	.byte  31 , 31 , 31 , 31 , 31 , 31
	.byte  31 , 31 , 31 , 30 , 30 , 30
	.byte  30 , 30 , 30 , 30 , 30 , 30
	.byte  30 , 30 , 30 , 30 , 30 , 29
	.byte  29 , 29 , 29 , 29 , 29 , 29
	.byte  29 , 29 , 29 , 29 , 29 , 29
	// **********************

	// **********************
	.byte  29 , 29 , 28 , 28 , 28 , 28
	.byte  28 , 28 , 28 , 28 , 28 , 28
	.byte  28 , 28 , 28 , 28

// only values indexed from 0 to 99 to stay on the 8 bit signed positive limit
// those values should be enough (z check may be included in the code)
projneg:
	.byte 64 , 64 , 64 , 64 , 65
	.byte 65 , 65 , 66 , 66 , 67
	.byte 67 , 67 , 68 , 68 , 68
	.byte 69 , 69 , 69 , 70 , 70
	.byte 71 , 71 , 71 , 72 , 72
	.byte 73 , 73 , 73 , 74 , 74
	.byte 75 , 75 , 76 , 76 , 77
	.byte 77 , 78 , 78 , 79 , 79
	.byte 80 , 80 , 81 , 81 , 82
	.byte 82 , 83 , 83 , 84 , 84
	.byte 85 , 85 , 86 , 87 , 87
	.byte 88 , 88 , 89 , 90 , 90
	.byte 91 , 92 , 92 , 93 , 94
	.byte 94 , 95 , 96 , 96 , 97
	.byte 98 , 99 , 100 , 100 , 101
	.byte 102 , 103 , 104 , 104 , 105
	.byte 106 , 107 , 108 , 109 , 110
	.byte 111 , 112 , 113 , 114 , 115
	.byte 116 , 117 , 118 , 119 , 120
	.byte 121 , 123 , 124 , 125 , 126        
	// **********************


// -------------------------------------------------
// Line clipping routine - data
// -------------------------------------------------
//vertex_clipped_index: 	.byte 0
clipping_routine_temp_x: 	.byte 0
clipping_routine_temp_y: 	.byte 0
clip_line_x1:	.byte 0,0		// if line to be drawn, then holds current/new x1 coordinate
clip_line_y1:	.byte 0,0		// if line to be drawn, then holds current/new y1 coordinate
clip_line_x2:	.byte 0,0		// if line to be drawn, then holds current/new x2 coordinate
clip_line_y2:	.byte 0,0		// if line to be drawn, then holds current/new y2 coordinate
clip_line_result:	.byte 0 		// passes the result whether line to be drawn or not. #0 = line rejected. #1 line accepted.
clip_line_reject:	.byte 0		// holds the code to reject line. 0 = draw line, 1 = reject line
calc_intersect_temp_1_low:	.byte 0
calc_intersect_temp_1_high:	.byte 0
calc_intersect_temp_2_low:	.byte 0
calc_intersect_temp_2_high:	.byte 0
calc_intersect_temp_3_low:	.byte 0
calc_intersect_temp_3_high:	.byte 0
calc_intersect_temp_4_low:	.byte 0
calc_intersect_temp_4_high:	.byte 0
calc_intersect_temp_5_low:	.byte 0
calc_intersect_temp_5_high:	.byte 0
calc_intersect_temp_6_low:	.byte 0	// new x value
calc_intersect_temp_6_high:	.byte 0	// new x value
calc_intersect_temp_7_low:	.byte 0	// new y value
calc_intersect_temp_7_high:	.byte 0	// new y value
calc_intersect_temp_sign:	.byte 0
calc_intersect_temp_debug:	.byte 0	// just a debug byte whilst developing the code
vertex_region_code_1:		.byte 0 	// region code of (x1,y1)
vertex_region_code_2:		.byte 0 	// region code of (x2,y2)
vertex_region_code_out:		.byte 0 	// temporary region code used in calculating intersect
x_temp: 					.byte 0,0
y_temp:						.byte 0
xy_temp_region:				.byte 0
clip_line_x: 				.word 0
clip_line_y: 				.word 0
// The clipping window is defined by 16 bit numbers
xwmin: 						.byte 80,0		// left hand x-value of clipping window
ywmin: 						.byte 64,0		// top hand y-value of clipping window
xwmax: 						.byte 240,0		// right hand x-value of clipping window
ywmax:						.byte 136,0		// bottom hand y-value of clipping window
test_line_x1:				.byte 0
test_line_y1:				.byte 0
test_line_x2:				.byte 0
test_line_y2:				.byte 0

cos_tables:
	.byte    63 , 63 , 62 , 61 , 58 , 56 , 52 , 48 
	.byte    44 , 39 , 34 , 29 , 23 , 17 , 10 , 4 
	.byte    254 , 247 , 241 , 235 , 229 , 223 , 218
	.byte    213 , 208 , 204 , 201 , 198 , 195 , 193
	.byte    192 , 192 , 192 , 192 , 194 , 196 
	.byte    198 , 201 , 205 , 209 , 214 , 219 , 224
	.byte    230 , 236 , 242 , 248 , 255 , 5 , 11 
	.byte    18 , 24 , 29 , 35 , 40 , 45 , 49 , 53 
	.byte    56 , 59 , 61 , 62 , 63 


sin_tables:     
	.byte    0 , 6 , 12 , 18 , 24 , 30 , 36 , 41 , 45
	.byte    50 , 53 , 57 , 59 , 61 , 63 , 63 , 63
	.byte    63 , 62 , 60 , 58 , 55 , 51 , 47 , 43 
	.byte    38 , 32 , 27 , 21 , 15 , 9 , 2 , 252
	.byte    245 , 239 , 233 , 227 , 222 , 216 , 211
	.byte    207 , 203 , 200 , 197 , 195 , 193 
	.byte    192 , 192 , 192 , 193 , 194 , 196 , 199
	.byte    202 , 206 , 210 , 215 , 220 , 226 , 232
	.byte    238 , 244 , 250 


// -------------------------------------------------
// Darkzone logo
// -------------------------------------------------


Colors: .fill bitmap_colors.getSize(), bitmap_colors.get(i)
Bitmap: .fill bitmap_bitmap.getSize(), bitmap_bitmap.get(i)


// -------------------------------------------------
// SID tune data
// -------------------------------------------------
//*=music.location "SID Music"
//	.fill music.size, music.getData(i)

// -------------------------------------------------
// Raster register coordinate update - floating logo
// -------------------------------------------------

y_coords: .fill 256, round([sin(toRadians(4*i*360/256))+1]/2*7)
x_coords: .fill 256, round([cos(toRadians(2*i*360/256))+1]/2*7)


// -------------------------------------------------
// Math based routines
// -------------------------------------------------
multiplicand_sign8:		.byte 0
multiplier_sign8:		.byte 0
multiplicand8:			.byte 0
multiplier8:			.byte 0	// high byte of product
sum8:					.byte 0	// low byte of product                  	

// used for the 16 bit addition & subtraction routines
num1lo:					.byte 0
num1hi:					.byte 0
num2lo:					.byte 0
num2hi:					.byte 0
resultlo:				.byte 0
resulthi:				.byte 0

// Allocation setup: T1,T2 and PRODUCT preferably on Zero-page.            
//                   square1_lo, square1_hi, square2_lo, square2_hi must be
//                   page aligned. Each table are 512 bytes. Total 2kb.    
//                                                                         
// Table generation: I:0..511                                              
//                   square1_lo = <((I*I)/4)                               
//                   square1_hi = >((I*I)/4)                               
//                   square2_lo = <(((I-255)*(I-255))/4)                   
//                   square2_hi = >(((I-255)*(I-255))/4)                   
//.pc = * "Multiplication tables for fast maths"
.align $100         // Alignment to the nearest page boundary saves a cycle
square1_lo:         .fill 512, <[[i*i]/4]
square1_hi:         .fill 512, >[[i*i]/4]
square2_lo:         .fill 512, <[[[i-255]*[i-255]]/4]
square2_hi:         .fill 512, >[[[i-255]*[i-255]]/4]

T1:                 .word 0
T2:                 .word 0
PRODUCT:            .word 0,0

mulcnd:             .byte 0,0
mulplr:             .byte 0,0
divisor:            .byte 0,0           // AKA the number that dividend is divided by
dividend:                               // AKA the number to be divided
result:             .byte 0,0           // the routine uses this to derive the calculated output.
remainder:          .byte 0,0

divend:             .byte 0,0
divsor:             .byte 0,0
sign:               .byte 0
setovr:             .byte $40
partial:            .byte 0,0
modulo:             .byte 0,0
result2:            .byte 0,0

// squares 0...510 high bytes
square_high:
	.byte  0 , 0 , 0 , 0 , 0
	.byte  0 , 0 , 0 , 0 , 0
	.byte  0 , 0 , 0 , 0 , 0
	.byte  0 , 0 , 0 , 0 , 0
	.byte  0 , 0 , 0 , 0 , 0
	.byte  0 , 0 , 0 , 0 , 0
	.byte  0 , 0 , 1 , 1 , 1
	.byte  1 , 1 , 1 , 1 , 1
	.byte  1 , 1 , 1 , 1 , 1
	.byte  1 , 2 , 2 , 2 , 2
	.byte  2 , 2 , 2 , 2 , 2
	.byte  2 , 3 , 3 , 3 , 3
	.byte  3 , 3 , 3 , 3 , 4
	.byte  4 , 4 , 4 , 4 , 4
	.byte  4 , 4 , 5 , 5 , 5
	.byte  5 , 5 , 5 , 5 , 6
	.byte  6 , 6 , 6 , 6 , 6
	.byte  7 , 7 , 7 , 7 , 7
	.byte  7 , 8 , 8 , 8 , 8
	.byte  8 , 9 , 9 , 9 , 9
	// ***************************

	.byte  9 , 9 , 10 , 10 , 10
	.byte  10 , 10 , 11 , 11 , 11
	.byte  11 , 12 , 12 , 12 , 12
	.byte  12 , 13 , 13 , 13 , 13
	.byte  14 , 14 , 14 , 14 , 15
	.byte  15 , 15 , 15 , 16 , 16
	.byte  16 , 16 , 17 , 17 , 17
	.byte  17 , 18 , 18 , 18 , 18
	.byte  19 , 19 , 19 , 19 , 20
	.byte  20 , 20 , 21 , 21 , 21
	.byte  21 , 22 , 22 , 22 , 23
	.byte  23 , 23 , 24 , 24 , 24
	.byte  25 , 25 , 25 , 25 , 26
	.byte  26 , 26 , 27 , 27 , 27
	.byte  28 , 28 , 28 , 29 , 29
	.byte  29 , 30 , 30 , 30 , 31
	.byte  31 , 31 , 32 , 32 , 33
	.byte  33 , 33 , 34 , 34 , 34
	.byte  35 , 35 , 36 , 36 , 36
	.byte  37 , 37 , 37 , 38 , 38
	// ***************************

	.byte  39 , 39 , 39 , 40 , 40
	.byte  41 , 41 , 41 , 42 , 42
	.byte  43 , 43 , 43 , 44 , 44
	.byte  45 , 45 , 45 , 46 , 46
	.byte  47 , 47 , 48 , 48 , 49
	.byte  49 , 49 , 50 , 50 , 51
	.byte  51 , 52 , 52 , 53 , 53
	.byte  53 , 54 , 54 , 55 , 55
	.byte  56 , 56 , 57 , 57 , 58
	.byte  58 , 59 , 59 , 60 , 60
	.byte  61 , 61 , 62 , 62 , 63
	.byte  63 , 64 , 64 , 65 , 65
	.byte  66 , 66 , 67 , 67 , 68
	.byte  68 , 69 , 69 , 70 , 70
	.byte  71 , 71 , 72 , 72 , 73
	.byte  73 , 74 , 74 , 75 , 76
	.byte  76 , 77 , 77 , 78 , 78
	.byte  79 , 79 , 80 , 81 , 81
	.byte  82 , 82 , 83 , 83 , 84
	.byte  84 , 85 , 86 , 86 , 87
	// ***************************

	.byte  87 , 88 , 89 , 89 , 90
	.byte  90 , 91 , 92 , 92 , 93
	.byte  93 , 94 , 95 , 95 , 96
	.byte  96 , 97 , 98 , 98 , 99
	.byte  100 , 100 , 101 , 101 , 102
	.byte  103 , 103 , 104 , 105 , 105
	.byte  106 , 106 , 107 , 108 , 108
	.byte  109 , 110 , 110 , 111 , 112
	.byte  112 , 113 , 114 , 114 , 115
	.byte  116 , 116 , 117 , 118 , 118
	.byte  119 , 120 , 121 , 121 , 122
	.byte  123 , 123 , 124 , 125 , 125
	.byte  126 , 127 , 127 , 128 , 129
	.byte  130 , 130 , 131 , 132 , 132
	.byte  133 , 134 , 135 , 135 , 136
	.byte  137 , 138 , 138 , 139 , 140
	.byte  141 , 141 , 142 , 143 , 144
	.byte  144 , 145 , 146 , 147 , 147
	.byte  148 , 149 , 150 , 150 , 151
	.byte  152 , 153 , 153 , 154 , 155
	// ***************************

	.byte  156 , 157 , 157 , 158 , 159
	.byte  160 , 160 , 161 , 162 , 163
	.byte  164 , 164 , 165 , 166 , 167
	.byte  168 , 169 , 169 , 170 , 171
	.byte  172 , 173 , 173 , 174 , 175
	.byte  176 , 177 , 178 , 178 , 179
	.byte  180 , 181 , 182 , 183 , 183
	.byte  184 , 185 , 186 , 187 , 188
	.byte  189 , 189 , 190 , 191 , 192
	.byte  193 , 194 , 195 , 196 , 196
	.byte  197 , 198 , 199 , 200 , 201
	.byte  202 , 203 , 203 , 204 , 205
	.byte  206 , 207 , 208 , 209 , 210
	.byte  211 , 212 , 212 , 213 , 214
	.byte  215 , 216 , 217 , 218 , 219
	.byte  220 , 221 , 222 , 223 , 224
	.byte  225 , 225 , 226 , 227 , 228
	.byte  229 , 230 , 231 , 232 , 233
	.byte  234 , 235 , 236 , 237 , 238
	.byte  239 , 240 , 241 , 242 , 243
	// ***************************

	.byte  244 , 245 , 246 , 247 , 248
	.byte  249 , 250 , 251 , 252 , 253
	.byte  254 

	// ***************************


// squares 0...510 low bytes
square_low:
	.byte  0 , 0 , 1 , 2 , 4
	.byte  6 , 9 , 12 , 16 , 20
	.byte  25 , 30 , 36 , 42 , 49
	.byte  56 , 64 , 72 , 81 , 90
	.byte  100 , 110 , 121 , 132 , 144
	.byte  156 , 169 , 182 , 196 , 210
	.byte  225 , 240 , 0 , 16 , 33
	.byte  50 , 68 , 86 , 105 , 124
	.byte  144 , 164 , 185 , 206 , 228
	.byte  250 , 17 , 40 , 64 , 88
	.byte  113 , 138 , 164 , 190 , 217
	.byte  244 , 16 , 44 , 73 , 102
	.byte  132 , 162 , 193 , 224 , 0
	.byte  32 , 65 , 98 , 132 , 166
	.byte  201 , 236 , 16 , 52 , 89
	.byte  126 , 164 , 202 , 241 , 24
	.byte  64 , 104 , 145 , 186 , 228
	.byte  14 , 57 , 100 , 144 , 188
	.byte  233 , 22 , 68 , 114 , 161
	.byte  208 , 0 , 48 , 97 , 146
	// ***************************

	.byte  196 , 246 , 41 , 92 , 144
	.byte  196 , 249 , 46 , 100 , 154
	.byte  209 , 8 , 64 , 120 , 177
	.byte  234 , 36 , 94 , 153 , 212
	.byte  16 , 76 , 137 , 198 , 4
	.byte  66 , 129 , 192 , 0 , 64
	.byte  129 , 194 , 4 , 70 , 137
	.byte  204 , 16 , 84 , 153 , 222
	.byte  36 , 106 , 177 , 248 , 64
	.byte  136 , 209 , 26 , 100 , 174
	.byte  249 , 68 , 144 , 220 , 41
	.byte  118 , 196 , 18 , 97 , 176
	.byte  0 , 80 , 161 , 242 , 68
	.byte  150 , 233 , 60 , 144 , 228
	.byte  57 , 142 , 228 , 58 , 145
	.byte  232 , 64 , 152 , 241 , 74
	.byte  164 , 254 , 89 , 180 , 16
	.byte  108 , 201 , 38 , 132 , 226
	.byte  65 , 160 , 0 , 96 , 193
	.byte  34 , 132 , 230 , 73 , 172
	// ***************************

	.byte  16 , 116 , 217 , 62 , 164
	.byte  10 , 113 , 216 , 64 , 168
	.byte  17 , 122 , 228 , 78 , 185
	.byte  36 , 144 , 252 , 105 , 214
	.byte  68 , 178 , 33 , 144 , 0
	.byte  112 , 225 , 82 , 196 , 54
	.byte  169 , 28 , 144 , 4 , 121
	.byte  238 , 100 , 218 , 81 , 200
	.byte  64 , 184 , 49 , 170 , 36
	.byte  158 , 25 , 148 , 16 , 140
	.byte  9 , 134 , 4 , 130 , 1
	.byte  128 , 0 , 128 , 1 , 130
	.byte  4 , 134 , 9 , 140 , 16
	.byte  148 , 25 , 158 , 36 , 170
	.byte  49 , 184 , 64 , 200 , 81
	.byte  218 , 100 , 238 , 121 , 4
	.byte  144 , 28 , 169 , 54 , 196
	.byte  82 , 225 , 112 , 0 , 144
	.byte  33 , 178 , 68 , 214 , 105
	.byte  252 , 144 , 36 , 185 , 78
	// ***************************

	.byte  228 , 122 , 17 , 168 , 64
	.byte  216 , 113 , 10 , 164 , 62
	.byte  217 , 116 , 16 , 172 , 73
	.byte  230 , 132 , 34 , 193 , 96
	.byte  0 , 160 , 65 , 226 , 132
	.byte  38 , 201 , 108 , 16 , 180
	.byte  89 , 254 , 164 , 74 , 241
	.byte  152 , 64 , 232 , 145 , 58
	.byte  228 , 142 , 57 , 228 , 144
	.byte  60 , 233 , 150 , 68 , 242
	.byte  161 , 80 , 0 , 176 , 97
	.byte  18 , 196 , 118 , 41 , 220
	.byte  144 , 68 , 249 , 174 , 100
	.byte  26 , 209 , 136 , 64 , 248
	.byte  177 , 106 , 36 , 222 , 153
	.byte  84 , 16 , 204 , 137 , 70
	.byte  4 , 194 , 129 , 64 , 0
	.byte  192 , 129 , 66 , 4 , 198
	.byte  137 , 76 , 16 , 212 , 153
	.byte  94 , 36 , 234 , 177 , 120
	// ***************************

	.byte  64 , 8 , 209 , 154 , 100
	.byte  46 , 249 , 196 , 144 , 92
	.byte  41 , 246 , 196 , 146 , 97
	.byte  48 , 0 , 208 , 161 , 114
	.byte  68 , 22 , 233 , 188 , 144
	.byte  100 , 57 , 14 , 228 , 186
	.byte  145 , 104 , 64 , 24 , 241
	.byte  202 , 164 , 126 , 89 , 52
	.byte  16 , 236 , 201 , 166 , 132
	.byte  98 , 65 , 32 , 0 , 224
	.byte  193 , 162 , 132 , 102 , 73
	.byte  44 , 16 , 244 , 217 , 190
	.byte  164 , 138 , 113 , 88 , 64
	.byte  40 , 17 , 250 , 228 , 206
	.byte  185 , 164 , 144 , 124 , 105
	.byte  86 , 68 , 50 , 33 , 16
	.byte  0 , 240 , 225 , 210 , 196
	.byte  182 , 169 , 156 , 144 , 132
	.byte  121 , 110 , 100 , 90 , 81
	.byte  72 , 64 , 56 , 49 , 42
	// ***************************

	.byte  36 , 30 , 25 , 20 , 16
	.byte  12 , 9 , 6 , 4 , 2
	.byte  1 

// -------------------------------------------------
// text mode colour wash table
// -------------------------------------------------
colour:      
  .byte $09,$09,$02,$02,$08 
  .byte $08,$0a,$0a,$0f,$0f 
  .byte $07,$07,$01,$01,$01 
  .byte $01,$01,$01,$01,$01 
  .byte $01,$01,$01,$01,$01 
  .byte $01,$01,$01,$07,$07 
  .byte $0f,$0f,$0a,$0a,$08 
  .byte $08,$02,$02,$09,$09 
  .byte $00,$00,$00,$00,$00



// DATA -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-= [ end ]

//-----------------------------------------------
// Import demo parts
//-----------------------------------------------
// FLD out the normal C64 screen to black
#import "code/demo_section_part_1.asm"
// Vector text: DARKZONE
#import "code/demo_section_part_2.asm"
// Vector text: AT
#import "code/demo_section_part_3.asm"
// Vector text: SYNTAX
#import "code/demo_section_part_4.asm"
// Vector text: *2019*
#import "code/demo_section_part_5.asm"
// Transition in DZ logo line by line
#import "code/demo_section_part_6.asm"
// Rotate DZ text under logo
#import "code/demo_section_part_7.asm"
// Print text to screen with credits
#import "code/demo_section_part_8.asm"

//-----------------------------------------------
// Import 8 & 16 bit math routines
//-----------------------------------------------
//#import "code/line_draw.asm"
#import "code/line_draw_$a000.asm"
#import "code/line_draw_$e000.asm"

//-----------------------------------------------
// Import 8 & 16 bit math routines. 
// a) Signed & unsiged multiply
// b) Signed & unsiged divide
//-----------------------------------------------
#import "code/math.asm"  
//-----------------------------------------------
// Import Cohen Sutherland line clipping routine
//-----------------------------------------------
#import "code/vector_line_clipping.asm"

//-----------------------------------------------
// Import print status & debug information
//-----------------------------------------------
#import "code/debug_status.asm"

//-----------------------------------------------
// Import block that initialises data variables
//-----------------------------------------------
#import "code/init_data_variables.asm"

//-----------------------------------------------
// Import block that initialises data variables
//-----------------------------------------------
#import "code/subs.asm"




//----------------------------------------------------------
// Print the music info while assembling SID1
.print ""
.print "SID Data"
.print "--------"
.print "location=$"+toHexString(part_1_music.location)
.print "init=$"+toHexString(part_1_music.init)
.print "play=$"+toHexString(part_1_music.play)
.print "songs="+part_1_music.songs
.print "startSong="+part_1_music.startSong
.print "size=$"+toHexString(part_1_music.size)
.print "name="+part_1_music.name
.print "author="+part_1_music.author
.print "copyright="+part_1_music.copyright

.print ""
.print "Additional tech data"
.print "--------------------"
.print "header="+part_1_music.header
.print "header version="+part_1_music.version
.print "flags="+toBinaryString(part_1_music.flags)
.print "speed="+toBinaryString(part_1_music.speed)
.print "startpage="+part_1_music.startpage
.print "pagelength="+part_1_music.pagelength


