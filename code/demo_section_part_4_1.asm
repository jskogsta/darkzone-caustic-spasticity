/* +---------------------------------------------------------------+
   Demo part 4 : Gradually display SYNTAX
   +---------------------------------------------------------------+ */


demo_section_part_4: {

	// IRQ setup - part 2
	sei
	// This causes the CPU to see RAM instead of KERNAL and
	// BASIC ROM at $E000-$FFFF and $A000-$BFFF respectively.
	//
	// This causes the CPU to see RAM everywhere except for
	// $D000-$E000, where the VIC-II, SID, CIA's etc are located.
	lda #$35
	sta $01
	// Setup raster IRQ
	SetupIRQ(irq_part4_0, part_4_irq0line, false)
	cli

	SwitchVICBank(vic_bank_3)
	SetHiresBitmapMode()
	SetScreenMemory(screen_memory_3 - vic_base_3)
	SetBitmapAddress(bitmap_address_3 - vic_base_3)

	FillScreenMemory(screen_memory_2, $f0)
	FillScreenMemory(screen_memory_3, $f0)

//// GRADUALLY DRAW OPEN A LINE
//
//	lda #198
//	sta horisontal_line_width
//
//	lda #107
//	sta horisontal_line_x1
//	sta horisontal_line_x2
//	// lets find half the width of the line.. as we will use that to gradually draw open the line
//	lda horisontal_line_width
//	lsr 
//	sta horisontal_line_iterations_open
//	sta horisontal_line_iterations_close
//	lda #127
//	sta horisontal_line_y
//
//draw_horisontal_line_open:
//	// draw line
//	lda horisontal_line_x1
//	sta x1
//	lda #0
//	sta x1+1
//	lda horisontal_line_y
//	sta y1
//
//	lda horisontal_line_x2
//	sta x2
//	lda #0
//	sta x2+1
//	lda horisontal_line_y
//	sta y2
//	jsr linedraw_e000
//	jsr linedraw_a000
//
//	// we need to put in a delay here, or else it will transition in too fast.. 
//	jsr time_delay_1
//
//	// move the x1 and x2 starting point
//	dec horisontal_line_x1
//	inc horisontal_line_x2
//	dec horisontal_line_iterations_open
//	bne draw_horisontal_line_open

// GRADUALLY PHASE IN THE DARKZONE TEXT 

	// clip line window: we have to set the clipping window
	lda #0
	sta xwmin 			// left hand x-value of clipping window
	sta xwmin+1
	lda #0
	sta ywmin			// top hand y-value of clipping window
	sta ywmin+1
	lda #250
	sta xwmax			// right hand x-value of clipping window
	lda #0
	sta xwmax+1
	lda #127
	sta ywmax			// bottom hand y-value of clipping window

	// so we have to use spacers in (x,y) directions to position the text where we want it.. 
	lda #34
	sta vector_SYNTAX_logo_coordinate_x_temp
	lda #0
	sta vector_SYNTAX_logo_coordinate_x2_temp
	lda #45
	sta vector_SYNTAX_logo_coordinate_y_temp

	// need to populate the variable for how many pixel rows we are moving the text up
	lda #45
	sta text_pixel_rows_move_temp

	// we need to set the rotational angle for the ONE rotation that is required to turn letters so they are readable - we only need to do this once as we are not animating the characters
	lda #31
	sta rx
	jsr rotate_SYNTAX_objects


move_SYNTAX_text_up:

	// lets now project the rotated objects onto screen coordinates
//	lda #100
//	sta AT_x
//	lda #0
//	sta AT_x+1
//	lda #30
//	sta AT_y
	lda #100
	sta SYNTAX_x
	lda #0
	sta SYNTAX_x+1
	lda #30
	sta SYNTAX_y

	jsr update_SYNTAX_projected_coordinates
	jsr draw_SYNTAX_vector_objects

	dec vector_SYNTAX_logo_coordinate_y_temp
	dec text_pixel_rows_move_temp
	bmi finished_moving_text_up
	jmp move_SYNTAX_text_up
finished_moving_text_up:

// GRADUALLY PHASE OUT THE DARKZONE TEXT 

	// need to populate the variable for how many pixel rows we are moving the text up
	lda text_pixel_rows_move
	sta text_pixel_rows_move_temp
	inc text_pixel_rows_move_temp
	inc text_pixel_rows_move_temp

move_SYNTAX_text_down:

	// lets now project the rotated objects onto screen coordinates
	lda #100
	sta AT_x
	lda #0
	sta AT_x+1
	lda #33
	sta AT_y

	inc vector_SYNTAX_logo_coordinate_y_temp

	jsr update_SYNTAX_projected_coordinates
	jsr draw_SYNTAX_vector_objects

	dec text_pixel_rows_move_temp
	bmi finished_moving_text_down
	jmp move_SYNTAX_text_down
finished_moving_text_down:

//// GRADUALLY DRAW CLOSE A LINE
//
//	lda #0
//	sta drawmode
//draw_horisontal_line_close:
//	// erase x1 point (the left most point)
//	lda horisontal_line_y
//	sta pointY
//	lda horisontal_line_x1
//	sta pointX
//	lda #0
//	sta pointX+1
//	jsr plotPoint
//
//	// erase x2 point (the right most point)
//	lda horisontal_line_y
//	sta pointY
//	lda horisontal_line_x2
//	sta pointX
//	lda #0
//	sta pointX+1
//	jsr plotPoint
//
//	// we need to put in a delay here, or else it will transition out too fast.. 
//	jsr time_delay_1
//
//	inc horisontal_line_x1
//	dec horisontal_line_x2
//	dec horisontal_line_iterations_close
//	bne draw_horisontal_line_close
//
//	// erase the final point (the one dot that remains on the line)
//	lda horisontal_line_y
//	sta pointY
//	lda horisontal_line_x1
//	sta pointX
//	lda #0
//	sta pointX+1
//	jsr plotPoint


	// We need to prep the screen and color buffer for the transition part.. 
	FillScreenMemory(screen_memory_2, $f0)
	FillScreenMemory(screen_memory_3, $f0)

	// Lets copy the bitmap into the primary screen buffer. We will need that loaded for the vector part.. 
	CopyBitmap(Bitmap, bitmap_address_2)
	CopyScreenMemory(Colors, screen_memory_2)

	// we have to set the variables that the demo_section_part_4 text rotations start on the right variables
	lda #88 								// 88 is middle centered
	sta vector_logo_coordinate_x_temp
	lda #0
	sta vector_logo_coordinate_x2_temp 		// used to sbc the x coord for drawing logo. starting with 0 and will add in 30 more for each character
	lda #60
	sta vector_logo_coordinate_y_temp

	// set the switch to move on from this setup part to the next demo part
	lda #%00100000
	sta active_demo_part					// which demo part is active - starting on part 1

	rts
}





// -------------------------------------------------------------------------------------------------------------------------
// Update Objects Coordinates : This routine will take the projected polar coordinates and map to screen coordinates. 
//
// Args: 
// 
//
// -------------------------------------------------------------------------------------------------------------------------
update_SYNTAX_projected_coordinates: {

	ldx vector_SYNTAX_logo_objects 				// we load the value 7, which means 8 characters that makes up the darkzone text
	stx vector_SYNTAX_logo_objects_temp

update_point_coordinates_on_objects:

	ldx vector_SYNTAX_logo_objects_temp

	// identifies the memory address to the number of points that the current object has as we have to loop through vex, vexx etc. & update coordinates
	lda vector_text_SYNTAX_n_lo,x 		// set up the memory pointer to the number of points that the current object holds
	sta v1
	lda vector_text_SYNTAX_n_hi,x 		// the first value that gets loaded is 7, which is to the letter E (last one)
	sta v2

	ldy #0
	lda (v1),y 					// load the value of how many POINTS the current object has - will use that as an offset in the loop below
	sta vector_SYNTAX_object_points

	// Update the memory pointers to the current object's rotated polar coordinate tables - we are going to read from these
	lda vector_text_SYNTAX_rot__vex_lo,x
	sta v_L__vex_lo
	lda vector_text_SYNTAX_rot__vex_hi,x
	sta v_L__vex_hi
	lda vector_text_SYNTAX_rot_vexx_lo,x
	sta v_L_vexx_lo
	lda vector_text_SYNTAX_rot_vexx_hi,x
	sta v_L_vexx_hi
	lda vector_text_SYNTAX_rot__vey_lo,x
	sta v_L__vey_lo
	lda vector_text_SYNTAX_rot__vey_hi,x
	sta v_L__vey_hi
	lda vector_text_SYNTAX_rot_vey2_lo,x
	sta v_L_vey2_lo
	lda vector_text_SYNTAX_rot_vey2_hi,x
	sta v_L_vey2_hi

	// Update the memory pointers to the current object's projected coordinate tables - we are going to write to these
	lda vector_text_SYNTAX_prj__vex_lo,x
	sta v_P__vex_lo
	lda vector_text_SYNTAX_prj__vex_hi,x
	sta v_P__vex_hi
	lda vector_text_SYNTAX_prj_vexx_lo,x
	sta v_P_vexx_lo
	lda vector_text_SYNTAX_prj_vexx_hi,x
	sta v_P_vexx_hi
	lda vector_text_SYNTAX_prj__vey_lo,x
	sta v_P__vey_lo
	lda vector_text_SYNTAX_prj__vey_hi,x
	sta v_P__vey_hi
	lda vector_text_SYNTAX_prj_vey2_lo,x
	sta v_P_vey2_lo
	lda vector_text_SYNTAX_prj_vey2_hi,x
	sta v_P_vey2_hi

update_point_coordinates:

	// we have to add in the offset to push points to the right as we need to space the logo out. 
	ldy vector_SYNTAX_object_points 		// we have to know how many POINTS we are going to work with (or have left as we rotate through the loop)
	lda (v_L__vex_lo), y
	sta num1lo
	lda (v_L_vexx_lo), y
	sta num1hi
	lda vector_SYNTAX_logo_coordinate_x_temp
	sta num2lo
	lda #0
	sta num2hi
	jsr add_16_bit
	ldy vector_SYNTAX_object_points 		// we have to know how many POINTS we are going to work with (or have left as we rotate through the loop)
	lda resultlo
	sta (v_P__vex_lo), y
	lda resulthi
	sta (v_P_vexx_lo), y

	// we now have to subtract out the spacer so the logo is drawn "backwards towards the left" as the last letter E is going to be drawn first
	ldy vector_SYNTAX_object_points
	lda (v_P__vex_lo), y
	sta num1lo
	lda (v_P_vexx_lo), y
	sta num1hi
	lda vector_SYNTAX_logo_coordinate_x2_temp
	sta num2lo
	lda #0
	sta num2hi
	jsr subtract_16_bit
	lda resultlo
	sta (v_P__vex_lo), y
	lda resulthi
	sta (v_P_vexx_lo), y

	ldy vector_SYNTAX_object_points
	lda (v_L__vey_lo), y 				// get the y rotated polar coordinate value
	adc vector_SYNTAX_logo_coordinate_y_temp	// we know that we will be within the 200 pixels in height and do not need to check for overflow
	sta (v_P__vey_lo), y
	lda #0
	sta (v_P_vey2_lo), y 

	dec vector_SYNTAX_object_points		// we have done one point, now reduce by one to get the next point
	bpl update_point_coordinates 	// check if we are at +0, which indicates that we still have to go one more round

	// we are done updating point coordinates now.. move on to the next object, but before doing that we have to add the spacer correction for the next character
	lda vector_SYNTAX_logo_coordinate_x2_temp
	adc #25
	sta vector_SYNTAX_logo_coordinate_x2_temp

	// we have completed one of the objects, so lets reduce by one and check if we have any more objects to loop through.. 
	dec vector_SYNTAX_logo_objects_temp
	bpl update_point_coordinates_on_objects_JMP
	jmp update_point_coordinates_on_objects_NEXT

update_point_coordinates_on_objects_JMP:
	jmp update_point_coordinates_on_objects

update_point_coordinates_on_objects_NEXT:

	// have to reset the logo character spacing to 0 as we are done projecting the logo
	lda #0
	sta vector_SYNTAX_logo_coordinate_x2_temp

	rts
}
SYNTAX_x:		.byte 0,0
SYNTAX_y:		.byte 0
// --------------------------------------------------------------------------------------------------------------------------------------------



// -------------------------------------------------------------------------------------------------------------------------
// Draw The Logo : This routine will draw the updated logo using the updated coordinates.
// -------------------------------------------------------------------------------------------------------------------------
draw_SYNTAX_vector_objects: {

	SwitchScreenBufferTop_SYNTAX()

	// now lets proceed with draing the next one
	ldx vector_SYNTAX_logo_objects
	stx vector_SYNTAX_logo_objects_temp

draw_objects:

	ldx vector_SYNTAX_logo_objects_temp

	// identifies the memory address to the number of lines that the current object has as we have to loop through that further down .. 
	lda vector_text_SYNTAX_l_lo,x
	sta v1
	lda vector_text_SYNTAX_n_hi,x
	sta v2
	ldy #0
	lda (v1),y
	sta vector_SYNTAX_object_lines

	// identifies the memory address to the number of points that the current object has as we have to loop through vex, vexx etc. & update coordinates
	lda vector_text_SYNTAX_n_lo,x
	sta v1
	lda vector_text_SYNTAX_n_hi,x
	sta v2
	ldy #0
	lda (v1),y 					// how many lines do we need to draw to complete the object?
	sta vector_SYNTAX_object_points

	ldy vector_SYNTAX_logo_objects_temp

	// get the reference pointers set up to the line segment definitions.. which we use to identify the coordinates for the line segments. 
	lda vector_text_SYNTAX_x1_lo,y
	sta v_x1_lo
	lda vector_text_SYNTAX_x1_hi,y
	sta v_x1_hi
	lda vector_text_SYNTAX_y1_lo,y
	sta v_y1_lo
	lda vector_text_SYNTAX_y1_hi,y
	sta v_y1_hi
	lda vector_text_SYNTAX_x2_lo,y
	sta v_x2_lo
	lda vector_text_SYNTAX_x2_hi,y
	sta v_x2_hi
	lda vector_text_SYNTAX_y2_lo,y
	sta v_y2_lo
	lda vector_text_SYNTAX_y2_hi,y
	sta v_y2_hi

	// Update the memory pointers to the current object's projected coordinate tables - we are going to write to these
	lda vector_text_SYNTAX_prj__vex_lo,y
	sta v_P__vex_lo 					// x1   = v_P__vex_lo
	lda vector_text_SYNTAX_prj__vex_hi,y
	sta v_P__vex_hi
	lda vector_text_SYNTAX_prj_vexx_lo,y
	sta v_P_vexx_lo 					// x1+1 = v_P_vexx_lo
	lda vector_text_SYNTAX_prj_vexx_hi,y
	sta v_P_vexx_hi
	lda vector_text_SYNTAX_prj__vey_lo,y
	sta v_P__vey_lo 					// y1   = v_P__vey_lo
	lda vector_text_SYNTAX_prj__vey_hi,y
	sta v_P__vey_hi
	lda vector_text_SYNTAX_prj_vey2_lo,y
	sta v_P_vey2_lo 					// y1+1 = v_P_vey2_lo
	lda vector_text_SYNTAX_prj_vey2_hi,y
	sta v_P_vey2_hi

draw_object_lines:

	// lets see if we need to clip the line. we have to use the screen projected coordinates and apply line clipping
	// x1 & x1+1
	ldy vector_SYNTAX_object_lines
	lda (v_x1_lo),y 			// this should give the offset to the coordinate we need
	tay
	lda (v_P__vex_lo),y 		// we use that offset against the rotated coordinate table to derive x1
	sta clip_line_x1 			// this is the old x1, which we send to the line clipping routine
	lda (v_P_vexx_lo),y
	sta clip_line_x1+1			// this is the old x1+1, which we send to the line clipping routine
	// y1 & y1+1
	ldy vector_SYNTAX_object_lines
	lda (v_y1_lo),y
	tay
	lda (v_P__vey_lo),y
	sta clip_line_y1			// this is the old y1, which we send to the line clipping routine
	lda (v_P_vey2_lo),y
	sta clip_line_y1+1			// this is the old y1+1, which we send to the line clipping routine
	// x2 & x12+1
	ldy vector_SYNTAX_object_lines
	lda (v_x2_lo),y 			// this should give the offset to the coordinate we need
	tay
	lda (v_P__vex_lo),y 		// we use that offset against the rotated coordinate table to derive x1
	sta clip_line_x2 			// this is the old x2, which we send to the line clipping routine
	lda (v_P_vexx_lo),y
	sta clip_line_x2+1 			// this is the old x2+1, which we send to the line clipping routine
	// y2 & y2+1
	ldy vector_SYNTAX_object_lines
	lda (v_y2_lo),y
	tay
	lda (v_P__vey_lo),y
	sta clip_line_y2 			// this is the old y2, which we send to the line clipping routine
	lda (v_P_vey2_lo),y
	sta clip_line_y2+1 			// this is the old y2+1, which we send to the line clipping routine

	// clip the line if required
	jsr CohenSutherlandLineClip

	// check if we can reject the line
	lda clip_line_reject
	cmp #1
	beq we_can_reject_the_line
	// we could not reject the line, so lets populate the line drawing routine's arguments
	ldx clip_line_x1
	stx x1
	ldx clip_line_x1+1
	stx x1+1
	ldx clip_line_y1
	stx y1
	ldx clip_line_y1+1
	stx y1+1
	ldx clip_line_x2
	stx x2
	ldx clip_line_x2+1
	stx x2+1
	ldx clip_line_y2
	stx y2
	ldx clip_line_y2+1
	stx y2+1
we_can_reject_the_line:

	// need to draw the line, but need to check which screen buffer we can draw to as we want to draw to the one that is not visible
    lda switch_flag 
    bne draw_to_secondary_screen_buffer 			// switch_flag is either 0 or 1. First iteration it is 1. bne = branch if zero flag is clear
	//jsr linedraw_a000
	jsr linedraw_e000
    jmp finished_drawing_to_screen
draw_to_secondary_screen_buffer:
	//jsr linedraw_e000
	jsr linedraw_a000
finished_drawing_to_screen:

	lda vector_SYNTAX_object_lines
	beq draw_object_lines_DONE 		// if zero, we are done and move on to the next object
	// we still have lines to draw.. 
	dec vector_SYNTAX_object_lines
	jmp draw_object_lines 			// we have more lines to draw - jump up and draw another

draw_object_lines_DONE:

	lda vector_SYNTAX_logo_objects_temp
	beq draw_objects_DONE 			// if zero, we are done drawing all the objects and we move on.. 
	dec vector_SYNTAX_logo_objects_temp
	jmp draw_objects

draw_objects_DONE:

	SwitchScreenBufferBottom_SYNTAX()

	rts
}



// -------------------------------------------------------------------------------------------------------------------------
// Rotate Objects Text: AT
// -------------------------------------------------------------------------------------------------------------------------
rotate_SYNTAX_objects: {

	lda vector_SYNTAX_logo_objects 		// load the number of objects that exist
	sta vector_SYNTAX_logo_objects_temp 	// store the number of objects that exist in a temp variable as we will loop through this below .. 

	// DRAW LOGO WITH 8 OBJECTS ----- START WITH DRAWING JUST 1 FIRST!!
	//	lda #0
	//	sta rx 						// set rotaion angle to 0

	ldx rx 

	lda cos_tables, x
	sta cube_c

	lda sin_tables, x
	sta cube_s

rotate_object_loop:

	ldx vector_SYNTAX_logo_objects_temp
	
	lda vector_text_SYNTAX_n_lo,x 		// update the pointer to the number of points the existing object has
	sta v1
	lda vector_text_SYNTAX_n_hi,x
	sta v2

	ldy #0
	lda (v1),y
	sta point_index 			// point_index now has the number of points that needs to be rotated etc. 

rotate_points_in_object_loop:
	// ROTATION ON Y AXES ////////////////////////////////////////////////////////////////////////
	// computes xd(np) = (c*xt+s*z(np))/offset
	
	// identifies the memory address to the current character Y polar coordinates and populates ZP 

	ldx vector_SYNTAX_logo_objects_temp
	lda vector_text_SYNTAX_y_lo,x
	sta v1
	lda vector_text_SYNTAX_y_hi,x
	sta v2

	ldy point_index
	//lda y_component,y
	lda (v1),y

	sta temp_y
	lda cube_c
	sta multiplicand8
	lda temp_y
	sta multiplier8
	jsr multiply_ab8 			// c * xt

	lda multiplier8
	sta prod 
	lda sum8 
	sta prod+1					// prod <--- c * xt

	ldy point_index

	lda cube_s
	sta multiplicand8

	ldx vector_SYNTAX_logo_objects_temp
	// identifies the memory address to the current character coodrinates and populates ZP 
	lda vector_text_SYNTAX_z_lo,x
	sta v1
	lda vector_text_SYNTAX_z_hi,x
	sta v2
	//lda z_component,y
	lda (v1),y 

	sta multiplier8

	jsr multiply_ab8 			// s * x(np)

	sec 
	lda prod+1
	sbc sum8
	sta prod+1
	lda prod
	adc multiplier8
	sta prod 					// prod <--- prod + s * z(np)

	jsr divide_prod_signed 		// divide prod by offset 64

	ldy point_index

	lda prod+1
	sta yd_component,y

	//computes zd(np) =(s*yt + c*z(np))/offset

	lda cube_s
	sta multiplicand8
	lda temp_y
	sta multiplier8

	jsr multiply_ab8 			// s * yt

	lda multiplier8
	sta prod
	lda sum8
	sta prod+1 					// prod <--- s * yt

	ldy point_index

	lda cube_c
	sta multiplicand8

	ldx vector_SYNTAX_logo_objects_temp
	// identifies the memory address to the current character coodrinates and populates ZP 
	lda vector_text_SYNTAX_z_lo,x
	sta v1
	lda vector_text_SYNTAX_z_hi,x
	sta v2
	//lda z_component,y
	lda (v1),y

	sta multiplier8

	jsr multiply_ab8 			// c * z(np)

	clc 
	lda prod+1
	adc sum8 
	sta prod+1
	lda prod 
	adc multiplier8
	sta prod 					// prod <--- prod + c * z(np)

	jsr divide_prod_signed
	ldy point_index

	lda prod+1
	sta zd_component,y 

	ldx vector_SYNTAX_logo_objects_temp
	lda vector_text_SYNTAX_x_lo,x
	sta v1
	lda vector_text_SYNTAX_x_hi,x
	sta v2

	//lda x_component,y
	lda (v1),y 

	sta xd_component,y 			// rem x stays the same

	//////////////////////////////////////////////////////////////////////////////

	//sta temp_z 	// used for the following formula 

	//////////////////////////////////////////////////////////////////////////////


	// PROJECTS XD //////////////////////////////////////////////////////////////
	// vx = 160 + (x*fs)/(z + fs)

	lda zd_component,y 
	bpl positive_zd

	sec
	lda #$00
	sbc zd_component,y 
	tax 						// takes complement of zd and puts it in x
	lda projneg,x 				// loads negative volue of projection coefficient

	jmp skip_positive_zd

positive_zd:
	ldx zd_component,y 

	lda projpos,x 				// loads positive value of projection coefficient

skip_positive_zd:
	sta multiplicand8
	lda xd_component,y 			// now project yd
	sta multiplier8

	jsr multiply_ab8 			// projpos or neg * xd_component

	jsr divide_signed 			// / 64

	ldy point_index

	clc 
	lda sum8
//	adc #160					// we know that the middle of screen #160 will not cause problem. Can disregard overflow as we know result will be ok.
	adc #140					// we know that the middle of screen #160 will not cause problem. Can disregard overflow as we know result will be ok.

	sta vex, y
	lda #0
	sta vexx, y 

// 
// This section of code was the original code I used. However, given the rotated coordinates are in polar coordinates; e.g. two's complement form
// the addition of #160 gave the impression that a buffer overflow was occurring and vexx was always set. That is not correct, and as long as we
// only add enough to keep the result <255 .. we do not have to check for overflow or do a signed to unsigned conversion etc. Given the vector objects
// are small and we only want to put them in the middle of the screen, this is ok and we can disregard vexx (which is the hi-byte) and always set that
// to 0 (zero). However, in later routines we have to address 16 bit additions and subtractions as we then are working on projected coordinates in
// non signed numbers; e.g. not in two's complement form.
//
//	bcs x1more
//	sta vex, y
//	lda #0
//	sta vexx, y 
//	jmp x1done
//
//x1more: 	
//
//	sta vex, y 					// x vertex
//	lda #1
//	sta vexx, y 
//
//x1done:
	// projects yd
	// vy = 100 + (y*fs)/(z + fs)

	lda zd_component, y 
	bpl positive_zd2

	sec
	lda #$00
	sbc zd_component,y 
	tax                     	//takes complement of zd and puts it in x 

	lda projneg, x          	//loads negative value of projection coefficient


	jmp skip_positive_zd2


positive_zd2:
	ldx zd_component, y    

	lda projpos, x          	//loads positive value of projection coefficient 

skip_positive_zd2:

	sta multiplicand8
	lda yd_component, y     	//now project yd  
	sta multiplier8 


	jsr multiply_ab8        	//projpos or neg * xd_component 

	jsr divide_signed       	// / 64

	ldy point_index 

	clc
	lda sum8
//	adc #100
	adc #70
	sta vey,y               	// y vertex 
	lda #0
	sta vey2,y

	// have to check whether we have now rotated & projected the last point in the object
	dec point_index 
	bpl jump_rotate_loop

	jmp start_storing_rotated_polar_coordinates 

jump_rotate_loop:
	jmp rotate_points_in_object_loop

start_storing_rotated_polar_coordinates:

//	lda vector_logo_objects 		// load how many objects we are going to manage
//	sta vector_logo_objects_temp 	// store the number of objects into a temp variable that we are going to count down in the loop below
//
//	ldx vector_logo_objects_temp	// load the number of objects into X as we are going to use that as an offset below

// Lets store the objects rotated polar coordinates 
//store_updated_coordinates:
store_rotated_polar_coordinates:

	ldx vector_SYNTAX_logo_objects_temp

	lda vector_text_SYNTAX_n_lo,x 		// set up the memory pointer to the number of points that the current object holds
	sta v1
	lda vector_text_SYNTAX_n_hi,x
	sta v2

	ldy #0
	lda (v1),y 					// load the value of how many points the current object has - will use that as an offset in the loop below
	sta vector_SYNTAX_object_points	// we store the number of points that we have in the current object

	// Update the memory pointers to the current object's rotated polar coordinate table
	lda vector_text_SYNTAX_rot__vex_lo,x
	sta v_L__vex_lo
	lda vector_text_SYNTAX_rot__vex_hi,x
	sta v_L__vex_hi
	lda vector_text_SYNTAX_rot_vexx_lo,x
	sta v_L_vexx_lo
	lda vector_text_SYNTAX_rot_vexx_hi,x
	sta v_L_vexx_hi
	lda vector_text_SYNTAX_rot__vey_lo,x
	sta v_L__vey_lo
	lda vector_text_SYNTAX_rot__vey_hi,x
	sta v_L__vey_hi
	lda vector_text_SYNTAX_rot_vey2_lo,x
	sta v_L_vey2_lo
	lda vector_text_SYNTAX_rot_vey2_hi,x
	sta v_L_vey2_hi

	ldy vector_SYNTAX_object_points 			// load the number of points we have remaining

continue_storing_object_rotated_polar_coordinates:

	// the current rotation logic above uses vex, vexx, vey & vey2 to store the rotated points. we need to traverse those points and store in the current object's data model itself
	lda vex, y
	sta (v_L__vex_lo), y 		// store the rotated value into the rotated polar coordinate. this is NOT corrected for screen coordinates yet. the update_coordinates_logo function will do that.
	lda vexx, y
	sta (v_L_vexx_lo), y
	lda vey, y
	sta (v_L__vey_lo), y
	lda vey2, y
	sta (v_L_vey2_lo), y

	dey 
	dec vector_SYNTAX_object_points
	bpl continue_storing_object_rotated_polar_coordinates
//	jmp done_storing_object_rotated_polar_coordinates

//continue_updating_coordinates:
//	jmp store_rotated_polar_coordinates

//done_storing_object_rotated_polar_coordinates:


	dec vector_SYNTAX_logo_objects_temp
	bpl rotate_object_loop_JMP
	jmp rotate_object_loop_NEXT

rotate_object_loop_JMP:
	jmp rotate_object_loop

rotate_object_loop_NEXT:


//	// all points have been rotated. Lets increment angle for next rotation and check if we need to reset to zero
//
//	inc rx
//
//	lda rx
//	cmp #63
//	bne rotation_angle_does_not_need_reset
//	// we have reached limit of rotation angle and we need to reset to zero
//	lda #$00
//	sta rx 


	inc rx
	inc rx
	inc rx


	lda rx
	cmp #63
	bcc rotation_angle_does_not_need_reset 		// using bcc as we are incrementing rx by more than 1, so we want to check if register is "less than data". Any value greater than and we reset rx
	// we have reached limit of rotation angle and we need to reset to zero
	lda #$00
	sta rx 


rotation_angle_does_not_need_reset:

	rts
}



// --------------------------------------------------------------------------------------------------------------------------------------------
// Data used in this routing
// --------------------------------------------------------------------------------------------------------------------------------------------

//horisontal_line_width:				.byte 0,0
//horisontal_line_x1:					.byte 0
//horisontal_line_x2:					.byte 0
//horisontal_line_y:					.byte 0
//horisontal_line_iterations_open:	.byte 0
//horisontal_line_iterations_close:	.byte 0
//
//text_pixel_rows_move:				.byte 45
//text_pixel_rows_move_temp:			.byte 0

// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=
//  IRQ Setup
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=

//
// For the vector double buffering technique to be working we have to verride the normal runtime IRQ's in the C64. Else we get flickering
// and bit distortion in the (line) drawing routines. Either way - we need IRQ's setup for music and other things, but just noting this as
// the first time I ran it without IRQ's set up, I could not understand why there was bit distortions in the drawing routines, but that was
// fixed when adding in custom IRQ handlers.
//
irq_part4_0: {
	irq_start(end)


	irq_end(irq_part4_1, part_4_textmodeswitchline)
end:
	rti
}

irq_part4_1: {
	irq_start(end)


	irq_end(irq_part4_2, part_4_rastercolorline)
end:
}

// Stable raster IRQ for color bars
irq_part4_2: {
	double_irq(end, irq_part4_3)

irq_part4_3:


	irq_end(irq_part4_0, part_4_irq0line)
end:
}


