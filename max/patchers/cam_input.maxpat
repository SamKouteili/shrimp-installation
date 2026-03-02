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
		"rect" : [ 100.0, 100.0, 600.0, 550.0 ],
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
		"description" : "Shrimp Camera Input — receives one camera via jit.net.recv",
		"digest" : "",
		"tags" : "",
		"style" : "",
		"subpatcher_template" : "",
		"assistshowspatchername" : 0,
		"boxes" : [
			{
				"box" : 				{
					"id" : "comment_title",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 30.0, 15.0, 200.0, 20.0 ],
					"text" : "Camera Input",
					"fontsize" : 14.0,
					"fontface" : 1,
					"presentation" : 1,
					"presentation_rect" : [ 5.0, 5.0, 200.0, 20.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "port_arg",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 1,
					"outlettype" : [ "" ],
					"patching_rect" : [ 30.0, 45.0, 120.0, 22.0 ],
					"text" : "loadmess #1"
				}
			},
			{
				"box" : 				{
					"id" : "port_prepend",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 1,
					"outlettype" : [ "" ],
					"patching_rect" : [ 30.0, 75.0, 80.0, 22.0 ],
					"text" : "prepend port"
				}
			},
			{
				"box" : 				{
					"id" : "net_recv",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 2,
					"outlettype" : [ "jit_matrix", "" ],
					"patching_rect" : [ 30.0, 110.0, 200.0, 22.0 ],
					"text" : "jit.net.recv @port 7401"
				}
			},
			{
				"box" : 				{
					"id" : "frame_buf",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 2,
					"outlettype" : [ "jit_matrix", "" ],
					"patching_rect" : [ 30.0, 150.0, 210.0, 22.0 ],
					"text" : "jit.matrix 4 char 640 480"
				}
			},
			{
				"box" : 				{
					"id" : "brcosa",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 2,
					"outlettype" : [ "jit_matrix", "" ],
					"patching_rect" : [ 30.0, 190.0, 200.0, 22.0 ],
					"text" : "jit.brcosa @brightness 0. @contrast 1. @saturation 1."
				}
			},
			{
				"box" : 				{
					"id" : "comment_brightness",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 320.0, 30.0, 80.0, 20.0 ],
					"text" : "brightness",
					"presentation" : 1,
					"presentation_rect" : [ 5.0, 30.0, 70.0, 20.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "bright_dial",
					"maxclass" : "dial",
					"numinlets" : 1,
					"numoutlets" : 1,
					"outlettype" : [ "float" ],
					"parameter_enable" : 0,
					"patching_rect" : [ 320.0, 55.0, 50.0, 50.0 ],
					"size" : 1.0,
					"presentation" : 1,
					"presentation_rect" : [ 10.0, 50.0, 50.0, 50.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "bright_scale",
					"maxclass" : "newobj",
					"numinlets" : 6,
					"numoutlets" : 1,
					"outlettype" : [ "" ],
					"patching_rect" : [ 320.0, 115.0, 130.0, 22.0 ],
					"text" : "scale 0 127 -1. 1."
				}
			},
			{
				"box" : 				{
					"id" : "bright_prepend",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 1,
					"outlettype" : [ "" ],
					"patching_rect" : [ 320.0, 145.0, 120.0, 22.0 ],
					"text" : "prepend brightness"
				}
			},
			{
				"box" : 				{
					"id" : "comment_contrast",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 400.0, 30.0, 80.0, 20.0 ],
					"text" : "contrast",
					"presentation" : 1,
					"presentation_rect" : [ 75.0, 30.0, 70.0, 20.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "contrast_dial",
					"maxclass" : "dial",
					"numinlets" : 1,
					"numoutlets" : 1,
					"outlettype" : [ "float" ],
					"parameter_enable" : 0,
					"patching_rect" : [ 400.0, 55.0, 50.0, 50.0 ],
					"size" : 1.0,
					"presentation" : 1,
					"presentation_rect" : [ 80.0, 50.0, 50.0, 50.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "contrast_scale",
					"maxclass" : "newobj",
					"numinlets" : 6,
					"numoutlets" : 1,
					"outlettype" : [ "" ],
					"patching_rect" : [ 400.0, 115.0, 130.0, 22.0 ],
					"text" : "scale 0 127 0. 2."
				}
			},
			{
				"box" : 				{
					"id" : "contrast_prepend",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 1,
					"outlettype" : [ "" ],
					"patching_rect" : [ 400.0, 145.0, 110.0, 22.0 ],
					"text" : "prepend contrast"
				}
			},
			{
				"box" : 				{
					"id" : "comment_saturation",
					"maxclass" : "comment",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 480.0, 30.0, 80.0, 20.0 ],
					"text" : "saturation",
					"presentation" : 1,
					"presentation_rect" : [ 145.0, 30.0, 70.0, 20.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "sat_dial",
					"maxclass" : "dial",
					"numinlets" : 1,
					"numoutlets" : 1,
					"outlettype" : [ "float" ],
					"parameter_enable" : 0,
					"patching_rect" : [ 480.0, 55.0, 50.0, 50.0 ],
					"size" : 1.0,
					"presentation" : 1,
					"presentation_rect" : [ 150.0, 50.0, 50.0, 50.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "sat_scale",
					"maxclass" : "newobj",
					"numinlets" : 6,
					"numoutlets" : 1,
					"outlettype" : [ "" ],
					"patching_rect" : [ 480.0, 115.0, 130.0, 22.0 ],
					"text" : "scale 0 127 0. 2."
				}
			},
			{
				"box" : 				{
					"id" : "sat_prepend",
					"maxclass" : "newobj",
					"numinlets" : 1,
					"numoutlets" : 1,
					"outlettype" : [ "" ],
					"patching_rect" : [ 480.0, 145.0, 120.0, 22.0 ],
					"text" : "prepend saturation"
				}
			},
			{
				"box" : 				{
					"id" : "preview",
					"maxclass" : "jit.pwindow",
					"numinlets" : 1,
					"numoutlets" : 2,
					"outlettype" : [ "jit_matrix", "" ],
					"patching_rect" : [ 30.0, 250.0, 160.0, 120.0 ],
					"presentation" : 1,
					"presentation_rect" : [ 5.0, 110.0, 160.0, 120.0 ]
				}
			},
			{
				"box" : 				{
					"id" : "outlet_matrix",
					"maxclass" : "outlet",
					"numinlets" : 1,
					"numoutlets" : 0,
					"patching_rect" : [ 30.0, 400.0, 30.0, 30.0 ],
					"comment" : "Camera matrix output"
				}
			}
		],
		"lines" : [
			{
				"patchline" : 				{
					"source" : [ "port_arg", 0 ],
					"destination" : [ "port_prepend", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "port_prepend", 0 ],
					"destination" : [ "net_recv", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "net_recv", 0 ],
					"destination" : [ "frame_buf", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "frame_buf", 0 ],
					"destination" : [ "brcosa", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "brcosa", 0 ],
					"destination" : [ "preview", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "brcosa", 0 ],
					"destination" : [ "outlet_matrix", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "bright_dial", 0 ],
					"destination" : [ "bright_scale", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "bright_scale", 0 ],
					"destination" : [ "bright_prepend", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "bright_prepend", 0 ],
					"destination" : [ "brcosa", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "contrast_dial", 0 ],
					"destination" : [ "contrast_scale", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "contrast_scale", 0 ],
					"destination" : [ "contrast_prepend", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "contrast_prepend", 0 ],
					"destination" : [ "brcosa", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "sat_dial", 0 ],
					"destination" : [ "sat_scale", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "sat_scale", 0 ],
					"destination" : [ "sat_prepend", 0 ]
				}
			},
			{
				"patchline" : 				{
					"source" : [ "sat_prepend", 0 ],
					"destination" : [ "brcosa", 0 ]
				}
			}
		]
	}
}
