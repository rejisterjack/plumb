package buffer

import (
	"net/http"
	"strconv"
	"testing"
)

func TestRepeatedReplayOwnsItsSnapshot(t *testing.T) {
	r := New(5)
	for i := 0; i < 100; i++ {
		r.Add(Entry{ID: strconv.Itoa(i), Body: []byte{byte(i)}, Headers: http.Header{"X-Test": {"a", "b"}}})
	}
	for _, e := range r.Last(5) {
		e.Body[0] = 0
		e.Headers["X-Test"][1] = "changed"
	}
	got := r.Last(5)
	if len(got) != 5 {
		t.Fatal(len(got))
	}
	for i, e := range got {
		if e.ID != strconv.Itoa(i+95) || e.Body[0] != byte(i+95) || e.Headers["X-Test"][1] != "b" {
			t.Fatalf("corrupted replay %d: %+v", i, e)
		}
	}
}
func BenchmarkReplayFive(b *testing.B) {
	r := New(50)
	e := Entry{Body: make([]byte, 4096), Headers: http.Header{"Content-Type": {"application/json"}}}
	for i := 0; i < 50; i++ {
		r.Add(e)
	}
	b.SetBytes(5 * 4096)
	b.RunParallel(func(pb *testing.PB) {
		for pb.Next() {
			r.Add(e)
			r.Last(5)
		}
	})
}
