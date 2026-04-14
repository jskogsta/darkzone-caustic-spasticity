/* +---------------------------------------------------------------+
   Demo part 2 : We will gradually display text onto screen as intro
   text - like: 

	   "DarkZone" .... "Represents" .... "@" .... "Syntax"
	   	  "Melbourne" .... "Australia" .... "Nov 2019"

	After which the screen is black .. and we can transition to next
	part...    
   +---------------------------------------------------------------+ 
   Versioning: 
   	v2_11: This is a working test which draws the DZ text below line
   +---------------------------------------------------------------+ */


demo_section_part_2: {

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
	SetupIRQ(irq_part2_0, part_2_irq0line, false)
	cli

	SwitchVICBank(vic_bank_3)
	SetHiresBitmapMode()
	SetScreenMemory(screen_memory_3 - vic_base_3)
	SetBitmapAddress(bitmap_address_3 - vic_base_3)

	FillScreenMemory(screen_memory_2, $f0)
	FillScreenMemory(screen_memory_3, $f0)

	lda #198
	sta horisontal_line_width

	lda #107
	sta horisontal_line_x1
	sta horisontal_line_x2
	// lets find half the width of the line.. as we will use that to gradually draw open the line
	lda horisontal_line_width
	lsr 
	sta horisontal_line_iterations_open
	sta horisontal_line_iterations_close
	lda #127
	sta horisontal_line_y

draw_horisontal_line_open:
	// draw line
	lda horisontal_line_x1
	sta x1
	lda #0
	sta x1+1
	lda horisontal_line_y
	sta y1

	lda horisontal_line_x2
	sta x2
	lda #0
	sta x2+1
	lda horisontal_line_y
	sta y2
	jsr linedraw_e000

	// we need to put in a delay here, or else it will transition in too fast.. 
	jsr time_delay_1

	// move the x1 and x2 starting point
	dec horisontal_line_x1
	inc horisontal_line_x2
	dec horisontal_line_iterations_open
	bne draw_horisontal_line_open



	// we have to set the starting variables to display the darkzone text. all vectors are in polar coordinates and centered middle screen
	// so we have to use spacers in (x,y) directions to position the text where we want it.. 
//	lda #88 								// 88 is middle centered
	lda #34
	sta vector_logo_coordinate_x_temp
	lda #0
	sta vector_logo_coordinate_x2_temp 		// used to sbc the x coord for drawing logo. starting with 0 and will add in 30 more for each character
//	lda #00 								// 0 is middle screen centered; e.g. line 100
	//lda #45
	lda #30
	sta vector_logo_coordinate_y_temp


	// we need to set the rotational angle for the ONE rotation that is required to turn letters so they are readable
	lda #31
	sta rx
	jsr rotate_objects

	// lets now project the rotated objects onto screen coordinates
	lda #100
	sta darkzone_x
	lda #0
	sta darkzone_x+1
	lda #30
	sta darkzone_y
	jsr update_darkzone_projected_coordinates
	jsr draw_darkzone_vector_objects
















	WaitForSpace()

	lda #0
	sta drawmode
draw_horisontal_line_close:
	// erase x1 point (the left most point)
	lda horisontal_line_y
	sta pointY
	lda horisontal_line_x1
	sta pointX
	lda #0
	sta pointX+1
	jsr plotPoint

	// erase x2 point (the right most point)
	lda horisontal_line_y
	sta pointY
	lda horisontal_line_x2
	sta pointX
	lda #0
	sta pointX+1
	jsr plotPoint

	// we need to put in a delay here, or else it will transition out too fast.. 
	jsr time_delay_1

	inc horisontal_line_x1
	dec horisontal_line_x2
	dec horisontal_line_iterations_close
	bne draw_horisontal_line_close

	// erase the final point (the one dot that remains on the line)
	lda horisontal_line_y
	sta pointY
	lda horisontal_line_x1
	sta pointX
	lda #0
	sta pointX+1
	jsr plotPoint

	WaitForSpace()





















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
	lda #%00000100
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
update_darkzone_projected_coordinates: {

	ldx vector_logo_objects 				// we load the value 7, which means 8 characters that makes up the darkzone text
	stx vector_logo_objects_temp

update_point_coordinates_on_objects:

	ldx vector_logo_objects_temp

	// identifies the memory address to the number of points that the current object has as we have to loop through vex, vexx etc. & update coordinates
	lda vector_font_n_lo,x 		// set up the memory pointer to the number of points that the current object holds
	sta v1
	lda vector_font_n_hi,x 		// the first value that gets loaded is 7, which is to the letter E (last one)
	sta v2

	ldy #0
	lda (v1),y 					// load the value of how many POINTS the current object has - will use that as an offset in the loop below
	sta vector_object_points

	// Update the memory pointers to the current object's rotated polar coordinate tables - we are going to read from these
	lda vector_font_rot__vex_lo,x
	sta v_L__vex_lo
	lda vector_font_rot__vex_hi,x
	sta v_L__vex_hi
	lda vector_font_rot_vexx_lo,x
	sta v_L_vexx_lo
	lda vector_font_rot_vexx_hi,x
	sta v_L_vexx_hi
	lda vector_font_rot__vey_lo,x
	sta v_L__vey_lo
	lda vector_font_rot__vey_hi,x
	sta v_L__vey_hi
	lda vector_font_rot_vey2_lo,x
	sta v_L_vey2_lo
	lda vector_font_rot_vey2_hi,x
	sta v_L_vey2_hi

	// Update the memory pointers to the current object's projected coordinate tables - we are going to write to these
	lda vector_font_prj__vex_lo,x
	sta v_P__vex_lo
	lda vector_font_prj__vex_hi,x
	sta v_P__vex_hi
	lda vector_font_prj_vexx_lo,x
	sta v_P_vexx_lo
	lda vector_font_prj_vexx_hi,x
	sta v_P_vexx_hi
	lda vector_font_prj__vey_lo,x
	sta v_P__vey_lo
	lda vector_font_prj__vey_hi,x
	sta v_P__vey_hi
	lda vector_font_prj_vey2_lo,x
	sta v_P_vey2_lo
	lda vector_font_prj_vey2_hi,x
	sta v_P_vey2_hi

update_point_coordinates:

	// we have to add in the offset to push points to the right as we need to space the logo out. 
	ldy vector_object_points 		// we have to know how many POINTS we are going to work with (or have left as we rotate through the loop)
	lda (v_L__vex_lo), y
	sta num1lo
	lda (v_L_vexx_lo), y
	sta num1hi
	lda vector_logo_coordinate_x_temp
	sta num2lo
	lda #0
	sta num2hi
	jsr add_16_bit
	ldy vector_object_points 		// we have to know how many POINTS we are going to work with (or have left as we rotate through the loop)
	lda resultlo
	sta (v_P__vex_lo), y
	lda resulthi
	sta (v_P_vexx_lo), y

	// we now have to subtract out the spacer so the logo is drawn "backwards towards the left" as the last letter E is going to be drawn first
	ldy vector_object_points
	lda (v_P__vex_lo), y
	sta num1lo
	lda (v_P_vexx_lo), y
	sta num1hi
	lda vector_logo_coordinate_x2_temp
	sta num2lo
	lda #0
	sta num2hi
	jsr subtract_16_bit
	lda resultlo
	sta (v_P__vex_lo), y
	lda resulthi
	sta (v_P_vexx_lo), y

	ldy vector_object_points
	lda (v_L__vey_lo), y 				// get the y rotated polar coordinate value
	adc vector_logo_coordinate_y_temp	// we know that we will be within the 200 pixels in height and do not need to check for overflow
	sta (v_P__vey_lo), y
	lda #0
	sta (v_P_vey2_lo), y 

	dec vector_object_points		// we have done one point, now reduce by one to get the next point
	bpl update_point_coordinates 	// check if we are at +0, which indicates that we still have to go one more round

	// we are done updating point coordinates now.. move on to the next object, but before doing that we have to add the spacer correction for the next character
	lda vector_logo_coordinate_x2_temp
	adc #25
	sta vector_logo_coordinate_x2_temp

	// we have completed one of the objects, so lets reduce by one and check if we have any more objects to loop through.. 
	dec vector_logo_objects_temp
	bpl update_point_coordinates_on_objects_JMP
	jmp update_point_coordinates_on_objects_NEXT

update_point_coordinates_on_objects_JMP:
	jmp update_point_coordinates_on_objects

update_point_coordinates_on_objects_NEXT:

	// have to reset the logo character spacing to 0 as we are done projecting the logo
	lda #0
	sta vector_logo_coordinate_x2_temp

	rts
}
darkzone_x:		.byte 0,0
darkzone_y:		.byte 0
// --------------------------------------------------------------------------------------------------------------------------------------------

// -------------------------------------------------------------------------------------------------------------------------
// Draw The Logo : This routine will draw the updated logo using the updated coordinates.
// -------------------------------------------------------------------------------------------------------------------------
draw_darkzone_vector_objects: {

//	SwitchScreenBufferTop()

	// now lets proceed with draing the next one
	ldx vector_logo_objects
	stx vector_logo_objects_temp

draw_objects:

	ldx vector_logo_objects_temp

	// identifies the memory address to the number of lines that the current object has as we have to loop through that further down .. 
	lda vector_font_l_lo,x
	sta v1
	lda vector_font_n_hi,x
	sta v2
	ldy #0
	lda (v1),y
	sta vector_object_lines

	// identifies the memory address to the number of points that the current object has as we have to loop through vex, vexx etc. & update coordinates
	lda vector_font_n_lo,x
	sta v1
	lda vector_font_n_hi,x
	sta v2
	ldy #0
	lda (v1),y 					// how many lines do we need to draw to complete the object?
	sta vector_object_points

	ldy vector_logo_objects_temp

	// get the reference pointers set up to the line segment definitions.. which we use to identify the coordinates for the line segments. 
	lda vector_font_x1_lo,y
	sta v_x1_lo
	lda vector_font_x1_hi,y
	sta v_x1_hi

	lda vector_font_y1_lo,y
	sta v_y1_lo
	lda vector_font_y1_hi,y
	sta v_y1_hi

	lda vector_font_x2_lo,y
	sta v_x2_lo
	lda vector_font_x2_hi,y
	sta v_x2_hi

	lda vector_font_y2_lo,y
	sta v_y2_lo
	lda vector_font_y2_hi,y
	sta v_y2_hi

	// Update the memory pointers to the current object's projected coordinate tables - we are going to write to these
	lda vector_font_prj__vex_lo,y
	sta v_P__vex_lo 					// x1   = v_P__vex_lo
	lda vector_font_prj__vex_hi,y
	sta v_P__vex_hi
	lda vector_font_prj_vexx_lo,y
	sta v_P_vexx_lo 					// x1+1 = v_P_vexx_lo
	lda vector_font_prj_vexx_hi,y
	sta v_P_vexx_hi
	lda vector_font_prj__vey_lo,y
	sta v_P__vey_lo 					// y1   = v_P__vey_lo
	lda vector_font_prj__vey_hi,y
	sta v_P__vey_hi
	lda vector_font_prj_vey2_lo,y
	sta v_P_vey2_lo 					// y1+1 = v_P_vey2_lo
	lda vector_font_prj_vey2_hi,y
	sta v_P_vey2_hi

draw_object_lines:

	ldy vector_object_lines
	lda (v_x1_lo),y 			// this should give the offset to the coordinate we need
	tay
	lda (v_P__vex_lo),y 		// we use that offset against the rotated coordinate table to derive x1
	sta x1
	lda (v_P_vexx_lo),y
	sta x1+1

	ldy vector_object_lines
	lda (v_y1_lo),y
	tay
	lda (v_P__vey_lo),y
	sta y1
	lda (v_P_vey2_lo),y
	sta y1+1

	ldy vector_object_lines
	lda (v_x2_lo),y 			// this should give the offset to the coordinate we need
	tay
	lda (v_P__vex_lo),y 		// we use that offset against the rotated coordinate table to derive x1
	sta x2
	lda (v_P_vexx_lo),y
	sta x2+1

	ldy vector_object_lines
	lda (v_y2_lo),y
	tay
	lda (v_P__vey_lo),y
	sta y2
	lda (v_P_vey2_lo),y
	sta y2+1

	// need to draw the line, but need to check which screen buffer we can draw to as we want to draw to the one that is not visible
//    lda switch_flag 
//    bne draw_to_secondary_screen_buffer 			// switch_flag is either 0 or 1. First iteration it is 1. bne = branch if zero flag is clear
	//jsr linedraw_a000
	jsr linedraw_e000
//    jmp finished_drawing_to_screen
//draw_to_secondary_screen_buffer:
	//jsr linedraw_e000
//	jsr linedraw_a000
//finished_drawing_to_screen:

	lda vector_object_lines
	beq draw_object_lines_DONE 		// if zero, we are done and move on to the next object
	// we still have lines to draw.. 
	dec vector_object_lines
	jmp draw_object_lines 			// we have more lines to draw - jump up and draw another

draw_object_lines_DONE:

	lda vector_logo_objects_temp
	beq draw_objects_DONE 			// if zero, we are done drawing all the objects and we move on.. 
	dec vector_logo_objects_temp
	jmp draw_objects

draw_objects_DONE:

//	SwitchScreenBufferBottom()

	rts
}




// --------------------------------------------------------------------------------------------------------------------------------------------
// Data used in this routing
// --------------------------------------------------------------------------------------------------------------------------------------------

horisontal_line_width:				.byte 0,0
horisontal_line_x1:					.byte 0
horisontal_line_x2:					.byte 0
horisontal_line_y:					.byte 0
horisontal_line_iterations_open:	.byte 0
horisontal_line_iterations_close:	.byte 0


// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=
//  IRQ Setup
// -=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=-=

//
// For the vector double buffering technique to be working we have to verride the normal runtime IRQ's in the C64. Else we get flickering
// and bit distortion in the (line) drawing routines. Either way - we need IRQ's setup for music and other things, but just noting this as
// the first time I ran it without IRQ's set up, I could not understand why there was bit distortions in the drawing routines, but that was
// fixed when adding in custom IRQ handlers.
//
irq_part2_0: {
	irq_start(end)


	irq_end(irq_part2_1, part_2_textmodeswitchline)
end:
	rti
}

irq_part2_1: {
	irq_start(end)


	irq_end(irq_part2_2, part_2_rastercolorline)
end:
}

// Stable raster IRQ for color bars
irq_part2_2: {
	double_irq(end, irq_part2_3)

irq_part2_3:


	irq_end(irq_part2_0, part_2_irq0line)
end:
}


