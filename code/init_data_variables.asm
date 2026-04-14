

init_data_variables: {

	// we have to set the variables that the demo_section_part_4 text rotations start on the right variables
	lda #88 								// 88 is middle centered
	sta vector_logo_coordinate_x_temp
	lda #0
	sta vector_logo_coordinate_x2_temp 		// used to sbc the x coord for drawing logo. starting with 0 and will add in 30 more for each character
	lda #60
	sta vector_logo_coordinate_y_temp


	lda #%00000001
//	lda #%00000100
//	lda #%00001000
//	lda #%00010000
//	lda #%00100000
//	lda #%10000000
	sta active_demo_part					// which demo part is active - starting on part 1

	lda #1
	sta switch_flag 						// initialize flag for double-buffering 

	lda #0
	sta rx 									// set rotaion angle to 0 as a starting point

	rts
}



