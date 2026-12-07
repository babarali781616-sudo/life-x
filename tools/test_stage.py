import json, sqlite3, tempfile, unittest, hashlib
from pathlib import Path
from stage_databases import stage, StageError, sha

class StageTests(unittest.TestCase):
    def setUp(self):
        self.temp=tempfile.TemporaryDirectory(); self.root=Path(self.temp.name); (self.root/'original').mkdir(); self.cp=self.root/'original'/'ClassPilot.sqlite'; self.suite=self.root/'original'/'BabarSuite.sqlite'; self.out=self.root/'staged'
        with sqlite3.connect(self.cp) as db:
            db.executescript('CREATE TABLE ZLOCALRECORD(ZKEY TEXT,ZKIND TEXT,ZPOSITION INT,ZPAYLOAD BLOB);CREATE TABLE Z_METADATA(ID INT);CREATE TABLE Z_PRIMARYKEY(ID INT);')
            for id in ('FAD6DFA5-7139-44B3-ACBA-89A6E42547E8','93E32BA7-94AB-489C-98EC-5014DE3FB69D'):
                db.execute('INSERT INTO ZLOCALRECORD VALUES(?,?,?,?)',('profile/'+id,'profile',0,json.dumps({'id':id}).encode()))
            db.execute('INSERT INTO ZLOCALRECORD VALUES(?,?,?,?)',('settings/preferences','settings',0,b'{}'))
            db.execute('INSERT INTO ZLOCALRECORD VALUES(?,?,?,?)',('meal/m1','meal',0,b'{"id":"m1","paisa":35000,"source":"Mess"}'))
        with sqlite3.connect(self.suite) as db:
            db.execute('CREATE TABLE state(id INTEGER PRIMARY KEY CHECK(id=1),json TEXT NOT NULL)'); db.execute('INSERT INTO state VALUES(1,?)',(json.dumps(dict(version=1,tasks=[],foods=[],foodLogs=[],workouts=[],weights=[],focus=[],restDays=[],checks={},preferences={})),))
    def tearDown(self): self.temp.cleanup()
    def test_roundtrip(self):
        before=(sha(self.cp),sha(self.suite)); m=stage(self.cp,self.suite,self.out,True); self.assertEqual(before,(sha(self.cp),sha(self.suite))); self.assertEqual(m['stores'][0]['verification']['summary']['mealPaisa'],{'Mess':35000}); self.assertTrue((self.out/'working'/'STAGING_ONLY').is_file()); self.assertFalse(m['productionApproved'])
        with sqlite3.connect(self.out/'working'/'ClassPilot.sqlite') as db: db.execute('DELETE FROM ZLOCALRECORD')
        self.assertEqual(before,(sha(self.cp),sha(self.suite))); self.assertEqual(sha(self.out/'backups'/'ClassPilot.sqlite'),m['stores'][0]['backupSHA256'])
    def test_no_confirmation(self):
        with self.assertRaises(StageError): stage(self.cp,self.suite,self.out)
        self.assertFalse(self.out.exists())
    def test_existing_destination_rejected(self):
        stage(self.cp,self.suite,self.out,True)
        with self.assertRaises(StageError): stage(self.cp,self.suite,self.out,True)
    def test_corrupt_second_store_rolls_back(self):
        self.suite.write_bytes(b'not a database'); before=sha(self.cp)
        with self.assertRaises(sqlite3.DatabaseError): stage(self.cp,self.suite,self.out,True)
        self.assertFalse(self.out.exists()); self.assertEqual(sha(self.cp),before); self.assertFalse(list(self.root.glob('.lifex-incomplete-*')))
    def test_unknown_profile_blocks(self):
        with sqlite3.connect(self.cp) as db: db.execute('DELETE FROM ZLOCALRECORD WHERE ZKIND="profile"')
        with self.assertRaises(StageError): stage(self.cp,self.suite,self.out,True)
        self.assertFalse(self.out.exists())
    def test_same_file_rejected(self):
        with self.assertRaises(StageError): stage(self.cp,self.cp,self.out,True)
    def test_unknown_schema_blocks(self):
        with sqlite3.connect(self.suite) as db: db.execute('CREATE TABLE unexpected(id INT)')
        with self.assertRaises(StageError): stage(self.cp,self.suite,self.out,True)
        self.assertFalse(self.out.exists())
if __name__=='__main__': unittest.main()
