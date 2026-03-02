{
	"patcher" : 	{
		"fileversion" : 1,
		"appversion" : 		{
			"major" : 8,
			"minor" : 6,
			"revision" : 0,
			"architecture" : "x64",
			"modernui" : 1
		},
		"classnamespace" : "box",
		"rect" : [ 100.0, 100.0, 900.0, 700.0 ],
		"bglocked" : 0,
		"openinpresentation" : 1,
		"default_fontsize" : 12.0,
		"default_fontface" : 0,
		"default_fontname" : "Arial",
		"gridonopen" : 1,
		"gridsize" : [ 15.0, 15.0 ],
		"gridsnaponopen" : 1,
		"objectsnaponopen" : 1,
		"statusbarvisible" : 2,
		"toolbarvisible" : 1,
		"lefttoolbarpinned" : 0,
		"toptoolbarpinned" : 0,
		"righttoolbarpinned" : 0,
		"bottomtoolbarpinned" : 0,
		"toolbars_unpinned_last_save" : 0,
		"tallnewobj" : 0,
		"boxanimatetime" : 200,
		"enablehscroll" : 1,
		"enablevscroll" : 1,
		"devicewidth" : 0.0,
		"description" : "Shrimp Compositor — blends two camera feeds",
		"digest" : "",
		"tags" : "",
		"style" : "",
		"subpatcher_template" : "",
		"assistshowspatchername" : 0,
		"boxes" : [
			{
				"box" : 				{
					"id" : "inlet_cam1",
					"maxclass" : "inlet",
					"numinlets" : 0,
					"numoutlets" : 1,
					"outlettype" : [ "jit_matrix" ],
					"patching_rect" : [ 60.0, 30.0, 30.0, 30.0 ],
					"comment" : "Camera 1 matrix input"
				}
			},
			{
				"box" : 				{
					"id" : "inlet_cam2",
					"maxclass" : "inlet",
					"numinlets" : 0,
					"numoutlets" : 1,
					"outlettype" : [ "jit_matrix" ],
					"patching_rect" : [ 300.0, 30.0, 30.0, 30.0 ],
					"comment" : "Camera 2 matrix input"
				}
			},
			{
				"box" : 				{
					"id" : "cam_a",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 2,
					"outlettype" : [ "jit_matrix", "" ],
					"patching_rect" : [ 60.0, 80.0, 210.0, 22.0 ],
					"text" : "jit.matrix 4 char 640 480 @name cam_a"
				}
			},
			{
				"box" : 				{
					"id" : "cam_b",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 2,
					"outlettype" : [ "jit_matrix", "" ],
					"patching_rect" : [ 300.0, 80.0, 210.0, 22.0 ],
					"text" : "jit.matrix 4 char 640 480 @name cam_b"
				}
			},
			{
				"box" : 				{
					"id" : "comment_blend",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 570.0, 130.0, 150.0, 20.0 ],
					"text" : "── Blend Mode ──"
				}
			},
			{
				"box" : 				{
					"id" : "blend_menu",
					"maxclass" : "umenu",
					"numinlets" : 1,
					"numoutlets" : 3,
					"outlettype" : [ "int", "", "" ],
					"parameter_enable" : 0,
					"patching_rect" : [ 570.0, 155.0, 140.0, 22.0 ],
					"items" : [ "additive", ",", "multiply", ",", "screen", ",", "difference", ",", "crossfade" ],
					"presentation" : 1,
					"presentation_rect" : [ 10.0, 10.0, 140.0, 22.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "blend_plus1",
					"maxclass" : "newobj",
					"numinlets" : 2,
					"numoutlets" : 1,
					"outlettype" : [ "int" ],
					"patching_rect" : [ 570.0, 185.0, 32.0, 22.0 ],
					"text" : "+ 1"
				}
			},
			{
				"box" : 				{
					"id" : "blend_gate",
					"maxclass" : "gate",
					"numinlets" : 6,
					"numoutlets" : 1,
					"outlettype" : [ "" ],
					"patching_rect" : [ 180.0, 280.0, 250.0, 22.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "trigger_blend",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 2,
					"outlettype" : [ "jit_matrix", "jit_matrix" ],
					"patching_rect" : [ 60.0, 130.0, 260.0, 22.0 ],
					"text" : "t jit_matrix jit_matrix"
				}
			},
			{
				"box" : 				{
					"id" : "blend_add",
					"maxclass" : "newobj",
					"numinlets" : 2,
					"numoutlets" : 2,
					"outlettype" : [ "jit_matrix", "" ],
					"patching_rect" : [ 60.0, 220.0, 160.0, 22.0 ],
					"text" : "jit.op @op + @val 128"
				}
			},
			{
				"box" : 				{
					"id" : "blend_mult",
					"maxclass" : "newobj",
					"numinlets" : 2,
					"numoutlets" : 2,
					"outlettype" : [ "jit_matrix", "" ],
					"patching_rect" : [ 150.0, 220.0, 100.0, 22.0 ],
					"text" : "jit.op @op *"
				}
			},
			{
				"box" : 				{
					"id" : "blend_screen",
					"maxclass" : "newobj",
					"numinlets" : 2,
					"numoutlets" : 2,
					"outlettype" : [ "jit_matrix", "" ],
					"patching_rect" : [ 240.0, 220.0, 270.0, 22.0 ],
					"text" : "jit.gl.pix @expr \"1.-((1.-in1)*(1.-in2))\""
				}
			},
			{
				"box" : 				{
					"id" : "blend_diff",
					"maxclass" : "newobj",
					"numinlets" : 2,
					"numoutlets" : 2,
					"outlettype" : [ "jit_matrix", "" ],
					"patching_rect" : [ 330.0, 220.0, 130.0, 22.0 ],
					"text" : "jit.op @op absdiff"
				}
			},
			{
				"box" : 				{
					"id" : "blend_xfade",
					"maxclass" : "newobj",
					"numinlets" : 3,
					"numoutlets" : 2,
					"outlettype" : [ "jit_matrix", "" ],
					"patching_rect" : [ 420.0, 220.0, 100.0, 22.0 ],
					"text" : "jit.xfade"
				}
			},
			{
				"box" : 				{
					"id" : "comment_mix",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 570.0, 220.0, 100.0, 20.0 ],
					"text" : "── Mix ──"
				}
			},
			{
				"box" : 				{
					"id" : "mix_dial",
					"maxclass" : "dial",
					"numinlets" : 1,
					"numoutlets" : 1,
					"outlettype" : [ "float" ],
					"parameter_enable" : 0,
					"patching_rect" : [ 570.0, 245.0, 60.0, 60.0 ],
					"size" : 1.0,
					"presentation" : 1,
					"presentation_rect" : [ 10.0, 45.0, 60.0, 60.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "mix_scale",
					"maxclass" : "newobj",
					"numinlets" : 6,
					"numoutlets" : 1,
					"outlettype" : [ "" ],
					"patching_rect" : [ 570.0, 315.0, 120.0, 22.0 ],
					"text" : "scale 0 127 0. 1."
				}
			},
			{
				"box" : 				{
					"id" : "comment_opacity",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 700.0, 220.0, 120.0, 20.0 ],
					"text" : "── Opacity ──"
				}
			},
			{
				"box" : 				{
					"id" : "opacity_dial",
					"maxclass" : "dial",
					"numinlets" : 1,
					"numoutlets" : 1,
					"outlettype" : [ "float" ],
					"parameter_enable" : 0,
					"patching_rect" : [ 700.0, 245.0, 60.0, 60.0 ],
					"size" : 1.0,
					"presentation" : 1,
					"presentation_rect" : [ 85.0, 45.0, 60.0, 60.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "opacity_scale",
					"maxclass" : "newobj",
					"numinlets" : 6,
					"numoutlets" : 1,
					"outlettype" : [ "" ],
					"patching_rect" : [ 700.0, 315.0, 120.0, 22.0 ],
					"text" : "scale 0 127 0. 1."
				}
			},
			{
				"box" : 				{
					"id" : "opacity_pack",
					"maxclass" : "newobj",
					"numinlets" : 2,
					"numoutlets" : 1,
					"outlettype" : [ "" ],
					"patching_rect" : [ 700.0, 345.0, 80.0, 22.0 ],
					"text" : "prepend val"
				}
			},
			{
				"box" : 				{
					"id" : "master_opacity",
					"maxclass" : "newobj",
					"numinlets" : 2,
					"numoutlets" : 2,
					"outlettype" : [ "jit_matrix", "" ],
					"patching_rect" : [ 180.0, 380.0, 200.0, 22.0 ],
					"text" : "jit.op @op * @val 255"
				}
			},
			{
				"box" : 				{
					"id" : "preview",
					"maxclass" : "jit.pwindow",
					"numinlets" : 1,
					"numoutlets" : 2,
					"outlettype" : [ "jit_matrix", "" ],
					"patching_rect" : [ 570.0, 380.0, 160.0, 120.0 ],
					"presentation" : 1,
					"presentation_rect" : [ 10.0, 120.0, 160.0, 120.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "outlet_matrix",
					"maxclass" : "outlet",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 180.0, 450.0, 30.0, 30.0 ],
					"comment" : "Composited matrix output"
				}
			}
		],
		"lines" : [
			{
				"patchline" : 				{
					"source" : [ "inlet_cam1", 0 ],
					"destination" : [ "cam_a", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "inlet_cam2", 0 ],
					"destination" : [ "cam_b", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "cam_a", 0 ],
					"destination" : [ "trigger_blend", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "trigger_blend", 0 ],
					"destination" : [ "blend_add", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "trigger_blend", 0 ],
					"destination" : [ "blend_mult", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "trigger_blend", 0 ],
					"destination" : [ "blend_screen", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "trigger_blend", 0 ],
					"destination" : [ "blend_diff", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "trigger_blend", 0 ],
					"destination" : [ "blend_xfade", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "trigger_blend", 1 ],
					"destination" : [ "blend_add", 1 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "cam_b", 0 ],
					"destination" : [ "blend_add", 1 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "cam_b", 0 ],
					"destination" : [ "blend_mult", 1 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "cam_b", 0 ],
					"destination" : [ "blend_screen", 1 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "cam_b", 0 ],
					"destination" : [ "blend_diff", 1 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "cam_b", 0 ],
					"destination" : [ "blend_xfade", 1 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "blend_add", 0 ],
					"destination" : [ "blend_gate", 1 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "blend_mult", 0 ],
					"destination" : [ "blend_gate", 2 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "blend_screen", 0 ],
					"destination" : [ "blend_gate", 3 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "blend_diff", 0 ],
					"destination" : [ "blend_gate", 4 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "blend_xfade", 0 ],
					"destination" : [ "blend_gate", 5 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "blend_menu", 0 ],
					"destination" : [ "blend_plus1", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "blend_plus1", 0 ],
					"destination" : [ "blend_gate", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "blend_gate", 0 ],
					"destination" : [ "master_opacity", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "mix_dial", 0 ],
					"destination" : [ "mix_scale", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "mix_scale", 0 ],
					"destination" : [ "blend_xfade", 2 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "opacity_dial", 0 ],
					"destination" : [ "opacity_scale", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "opacity_scale", 0 ],
					"destination" : [ "opacity_pack", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "opacity_pack", 0 ],
					"destination" : [ "master_opacity", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "master_opacity", 0 ],
					"destination" : [ "preview", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "master_opacity", 0 ],
					"destination" : [ "outlet_matrix", 0 ]
				}
			}
		]
	}
}
