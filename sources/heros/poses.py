"""Contrôle du squelette réellement échantillonné dans Godot par verifier.gd.
Le rendu est un rendu d'atelier, pas une capture de l'écran du jeu.
"""
import bpy,json,os
from pathlib import Path
from mathutils import Vector
from math import radians
here=Path(__file__).resolve().parent
scene=bpy.context.scene
for side in ("D","G"): bpy.data.objects["Gant"+side].hide_render=True
scene.render.engine='CYCLES'
scene.cycles.device='CPU'
scene.cycles.samples=4
scene.cycles.max_bounces=2
scene.cycles.use_denoising=True
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
scene.render.resolution_x=1670
scene.render.resolution_y=1560
scene.view_settings.view_transform='AgX'
scene.view_settings.look='AgX - Medium High Contrast'
scene.world=bpy.data.worlds.new("Ciel")
scene.world.color=(.64,.77,1.0)
bpy.ops.object.camera_add()
cam=bpy.context.object
scene.camera=cam
cam.data.type='ORTHO'
cam.data.ortho_scale=9.18
def regarder(ob,target):
    ob.rotation_euler=(Vector(target)-ob.location).to_track_quat('-Z','Y').to_euler()
def lumiere(position,power,size,color):
    bpy.ops.object.light_add(type='AREA',location=position)
    ob=bpy.context.object
    ob.data.energy=power
    ob.data.shape='DISK'
    ob.data.size=size
    ob.data.color=color
    regarder(ob,(0,0,4))
lumiere((4,7,10),990,5,(1.,.79,.65))
lumiere((-3,5,7),440,3,(.77,.91,1.))
lumiere((0,-3,6),940,2.4,(1.,.64,.39))
for i in range(6):
    bpy.data.objects['Squelette'+str(i)].children[0].hide_render=True
    bpy.data.objects['Jouet'+str(i)].hide_render=True
callbacks=json.loads((Path(os.environ['TMPDIR'])/'poses.json').read_text())
actions="idle run jump roll slide crouch crawl climb aim fire reload vacuum panic wash win land".split()
for item in callbacks:
    index=actions.index(item['pose'])
    i=item['i']
    ob=bpy.data.objects['Squelette'+str(i)]
    actor=ob.copy()
    bpy.context.collection.objects.link(actor)
    child=ob.children[0].copy()
    child.hide_render=False
    child.parent=actor
    child.modifiers[0].object=actor
    bpy.context.collection.objects.link(child)
    actor.rotation_euler.z=radians([18,56,143,80,54,76,97,145,74,-66,32,55,31,16,3,36][index])
    actor.location=(2.18*(1.5-index%4)+(.25 if index==8 else 0),0,2.07*(3-index//4))
    for nom,(quat,loc,scale) in item['os'].items():
        pb=actor.pose.bones[nom]
        pb.rotation_mode='QUATERNION'
        pb.rotation_quaternion=quat
        pb.location=loc
        pb.scale=scale
    if item['arme']>=0:
        toy=bpy.data.objects['Jouet'+str(item['arme'])].copy()
        toy.hide_render=False
        bpy.context.collection.objects.link(toy)
        toy.parent=actor
        toy.location=item['point']
        toy.rotation_mode='QUATERNION'
        toy.rotation_quaternion=item['orientation']
cam.location=(0,12,4.7)
regarder(cam,(0,0,3.985))
scene.render.use_stamp_filename=False
scene.render.use_stamp_date=False
scene.render.filepath=str(here/'Poses.png')
bpy.ops.render.render(write_still=True)
