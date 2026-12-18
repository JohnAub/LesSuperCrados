"""Planche de contrôle des formes, couleurs et accessoires, en rendu CPU."""
from pathlib import Path
import bpy
from mathutils import Vector
from math import radians
here=Path(__file__).resolve().parent
scene=bpy.context.scene
for side in ("D","G"): bpy.data.objects["Gant"+side].hide_render=True
scene.render.engine='CYCLES'
scene.cycles.device='CPU'
scene.cycles.samples=6
scene.cycles.max_bounces=2
scene.cycles.use_denoising=True
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
scene.render.resolution_x=1490
scene.render.resolution_y=795
scene.view_settings.view_transform='AgX'
scene.view_settings.look='AgX - Medium High Contrast'
scene.world=bpy.data.worlds.new("Ciel")
scene.world.color=(.64,.77,1.0)
bpy.ops.object.camera_add()
cam=bpy.context.object
scene.camera=cam
cam.data.type='ORTHO'
cam.data.ortho_scale=7.85
def regarder(ob,target):
    ob.rotation_euler=(Vector(target)-ob.location).to_track_quat('-Z','Y').to_euler()
def lumiere(position,power,size,color):
    bpy.ops.object.light_add(type='AREA',location=position)
    ob=bpy.context.object
    ob.data.energy=power
    ob.data.shape='DISK'
    ob.data.size=size
    ob.data.color=color
    regarder(ob,(0,0,.8))
lumiere((4,4,6),430,4,(1.,.79,.65))
lumiere((-3,2,4),220,3,(.77,.91,1.))
lumiere((0,-3,3),470,2.4,(1.,.64,.39))
# Deux rangs de la même distribution : face et dos.
for i in range(6):
    ob=bpy.data.objects['Squelette'+str(i)]
    ob.location=(1.225*(2.5-i),0,1.945)
    ob.rotation_euler.z=radians(11)
    rear=ob.copy()
    bpy.context.collection.objects.link(rear)
    child=ob.children[0].copy()
    child.parent=rear
    child.modifiers[0].object=rear
    bpy.context.collection.objects.link(child)
    rear.rotation_euler.z=radians(192)
    rear.location.z=0
    for actor in [ob,rear]:
        for s,sign in [('D',1),('G',-1)]:
            p=actor.pose.bones['Bras'+s]
            p.rotation_mode='XYZ'
            p.rotation_euler.z=sign*.25
            q=actor.pose.bones['Coude'+s]
            q.rotation_mode='XYZ'
            q.rotation_euler.x=.49
    toy=bpy.data.objects['Jouet'+str(i)]
    toy.hide_render=True
cam.location=(0,12,2.77)
regarder(cam,(0,0,1.88))
scene.render.use_stamp_filename=False
scene.render.use_stamp_date=False
scene.render.filepath=str(here/'Galerie.png')
bpy.ops.render.render(write_still=True)
